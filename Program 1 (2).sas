/**************************************************************************
TASK 1: DATA IMPORT AND DESCRIPTION
Dataset: Spotify Tracks Dataset
Objective: Import dataset, describe variables, handle missing values
**************************************************************************/

/* Step 1: Set file path */
%let filepath = '/home/u64279053/spotify.csv';

/* Step 2: Import dataset */
PROC IMPORT DATAFILE=&filepath
    OUT=spotify_raw
    DBMS=CSV
    REPLACE;
    GETNAMES=YES;
RUN;

/* Step 3: Check structure and first few observations */
PROC CONTENTS DATA=spotify_raw;
RUN;

PROC PRINT DATA=spotify_raw (OBS=10);
RUN;

/* Step 4: Handle missing values (if any) */
PROC MEANS DATA=spotify_raw N NMISS;
RUN;

/* Step 5: Remove rows with missing target values */
DATA spotify_clean;
    SET spotify_raw;
    IF popularity ^= .; /* Assuming popularity is target */
RUN;

/* Step 6: Create a derived binary variable - High Popularity */
DATA spotify_clean;
    SET spotify_clean;
    IF popularity >= 60 THEN high_popularity = 1;
    ELSE high_popularity = 0;
RUN;

/**************************************************************************
TASK 2: EXPLORATORY DATA ANALYSIS (EDA)
**************************************************************************/

/* Histogram of Popularity */
PROC SGPLOT DATA=spotify_clean;
    TITLE "Distribution of Track Popularity";
    HISTOGRAM popularity / FILLATTRS=(COLOR=blue);
    DENSITY popularity;
RUN;

/* Scatter Plot: Danceability vs Energy */
PROC SGSCATTER DATA=spotify_clean;
    TITLE "Danceability vs Energy (Colored by Popularity)";
    PLOT danceability*energy / GROUP=high_popularity;
RUN;

/* Box Plot: Popularity by Genre */
PROC SGPLOT DATA=spotify_clean;
    TITLE "Boxplot of Popularity across Genres";
    VBOX popularity / CATEGORY=genre FILLATTRS=(COLOR=green);
RUN;

/* Correlation Heatmap: Acousticness, Energy, Danceability, Loudness, Valence */
PROC CORR DATA=spotify_clean PLOTS(MAXPOINTS=NONE)=matrix(histogram);
    VAR acousticness energy danceability loudness valence tempo;
RUN;

/**************************************************************************
TASK 3: ASSOCIATION ANALYSIS
**************************************************************************/

/* Continuous variable correlation */
PROC CORR DATA=spotify_clean PEARSON;
    VAR danceability energy valence acousticness loudness tempo duration_ms;
    WITH popularity;
RUN;

/* Cross-tab for categorical vs binary popularity */
PROC FREQ DATA=spotify_clean;
    TABLES genre*high_popularity / CHISQ;
RUN;

/**************************************************************************
MODEL 1: Predictive Modeling using PROC GLMSELECT
Objective: Variable selection for predicting popularity (continuous)
**************************************************************************/

PROC GLMSELECT DATA=spotify_clean
    PLOTS=ALL;
    MODEL popularity = danceability energy valence acousticness loudness tempo duration_ms instrumentalness speechiness liveness
                      / SELECTION=STEPWISE(STOP=CV) CVMETHOD=RANDOM(5);
RUN;

/**************************************************************************
MODEL 2: Binary Logistic Regression
Objective: Predict if a track is highly popular
**************************************************************************/
PROC LOGISTIC DATA=spotify_clean PLOTS(MAXPOINTS=NONE)=ROC;
    CLASS genre (PARAM=REF);
    MODEL high_popularity(event='1') = danceability energy valence acousticness loudness tempo 
                                       speechiness liveness duration_ms
                                       / SELECTION=STEPWISE;
    OUTPUT OUT=logit_out P=pred_prob;
RUN;

/**************************************************************************
MODEL 3: Multiple Logistic Regression (Multi-class)
Objective: Predict popularity categories (Low, Medium, High)
**************************************************************************/
/* Step 1: Create 3-level popularity category */
DATA spotify_multi;
    SET spotify_clean;
    IF popularity < 40 THEN pop_level = "Low";
    ELSE IF popularity < 70 THEN pop_level = "Medium";
    ELSE pop_level = "High";
    pop_level = strip(pop_level); /* removes any hidden spaces */
RUN;

/* Step 2: Check levels */
PROC FREQ DATA=spotify_multi;
    TABLES pop_level;
RUN;

/* Step 3: Run multinomial logistic regression */
PROC HPLOGISTIC DATA=spotify_multi;
    CLASS genre pop_level (REF='Low');
    MODEL pop_level = danceability energy valence loudness tempo acousticness
                      / LINK=GLOGIT;
    OUTPUT OUT=spotify_pred PREDICTED=Prob;  /* ✅ correct keyword */
RUN;

/* Step 4: View predicted probabilities */
PROC PRINT DATA=spotify_pred (OBS=10);
RUN;

/*****VISUALIZATION REQUIREMENTS*****/

/**************************************************************************
Graph 1: Histogram of Track Popularity
**************************************************************************/
PROC SGPLOT DATA=spotify_clean;
    TITLE "Distribution of Track Popularity Across All Genres";
    HISTOGRAM popularity / FILLATTRS=(COLOR=royalblue);
    DENSITY popularity / LINEATTRS=(COLOR=red THICKNESS=3);
    XAXIS LABEL="Popularity Score (0–100)";
    YAXIS LABEL="Number of Tracks";
RUN;
/**************************************************************************
Graph 2: Scatter Plot - Danceability vs Energy
**************************************************************************/
PROC SGSCATTER DATA=spotify_clean;
    TITLE "Danceability vs Energy by Popularity Level";
    PLOT danceability*energy / GROUP=high_popularity;
RUN;
/**************************************************************************
Graph 3: Boxplot - Popularity by Genre
**************************************************************************/
PROC SGPLOT DATA=spotify_clean;
    TITLE "Popularity Distribution Across Music Genres";
    VBOX popularity / CATEGORY=genre
        FILLATTRS=(COLOR=lightblue)
        LINEATTRS=(COLOR=darkblue)
        DATASKIN=GLOSS; /* optional for better look */
    XAXIS LABEL="Music Genre" FITPOLICY=STAGGER; /* ✅ correct syntax */
    YAXIS LABEL="Popularity Score";
RUN;
/**************************************************************************
Graph 4: Correlation Matrix Heatmap (Full Plot Enabled)
**************************************************************************/
PROC CORR DATA=spotify_clean 
          PLOTS(MAXPOINTS=NONE)=MATRIX(HISTOGRAM);  /* ✅ correct syntax */
    VAR acousticness danceability energy loudness valence tempo speechiness;
    TITLE "Correlation Matrix of Key Audio Features";
RUN;
/**************************************************************************
Graph 5: Decision Tree - High Popularity Prediction
**************************************************************************/

/* Ensure target is categorical (convert numeric 0/1 to labels if needed) */
DATA spotify_tree;
    SET spotify_clean;
    IF high_popularity = 1 THEN high_popularity_label = "High";
    ELSE high_popularity_label = "Low";
RUN;

/* Build decision tree */
PROC HPSPLIT DATA=spotify_tree SEED=123;
    CLASS high_popularity_label genre;
    MODEL high_popularity_label =
        danceability energy valence acousticness loudness tempo genre;
    GROW CHAID;
    PRUNE COSTCOMPLEXITY;
    TITLE "Decision Tree for Predicting High Popularity Songs";
RUN;

















