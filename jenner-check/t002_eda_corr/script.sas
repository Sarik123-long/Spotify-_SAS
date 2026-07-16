/**************************************************************************
TASK 2: EXPLORATORY DATA ANALYSIS (EDA)
**************************************************************************/

/* Step 2: Load sample data (inline datalines standing in for the CSV import) */
DATA spotify_raw;
    INFILE DATALINES DSD DLM=',';
    INPUT track_id :$40. track_name :$40. artist :$40. genre :$40. popularity danceability energy valence acousticness loudness tempo duration_ms instrumentalness speechiness liveness;
    DATALINES;
1,Sunset Drive,Alpha Waves,pop,72,0.75,0.68,0.55,0.12,-5.2,120.4,210000,0.001,0.05,0.11
2,Night Walk,Beta Crew,rock,45,0.42,0.81,0.30,0.02,-4.1,140.2,250000,0.15,0.07,0.34
3,Ocean Breeze,Chill Society,jazz,58,0.55,0.40,0.62,0.65,-9.8,95.6,300000,0.35,0.04,0.10
4,Fireworks,DJ Pulse,electronic,88,0.83,0.90,0.75,0.03,-3.5,128.0,195000,0.02,0.09,0.22
5,Quiet Room,Echo Falls,classical,61,0.25,0.15,0.20,0.92,-18.4,60.2,320000,0.85,0.03,0.08
6,Highway Star,Fast Lane,rock,65,0.48,0.85,0.45,0.01,-4.8,150.5,220000,0.10,0.06,0.40
7,City Lights,Groove Union,pop,42,0.78,0.72,0.68,0.08,-5.0,118.3,205000,0.00,0.08,0.15
8,Deep Blue,Harmony Set,jazz,40,0.50,0.35,0.50,0.70,-10.2,90.1,280000,0.40,0.05,0.12
9,Electric Sky,Ion Storm,electronic,53,0.88,0.95,0.80,0.02,-2.9,132.0,190000,0.01,0.10,0.25
10,Silent Hall,Keys Ensemble,classical,25,0.20,0.10,0.18,0.95,-20.1,55.0,340000,0.90,0.02,0.07
11,Rooftop,Lunar Bloom,pop,70,0.72,0.65,0.58,0.15,-5.5,121.0,215000,0.00,0.06,0.13
12,Overdrive,Metal Forge,rock,52,0.44,0.88,0.35,0.01,-4.0,155.0,230000,0.20,0.08,0.45
13,Blue Note,North Jazz,jazz,63,0.53,0.38,0.55,0.68,-9.5,92.0,290000,0.38,0.04,0.11
14,Bass Drop,Omega Beats,electronic,85,0.80,0.92,0.72,0.02,-3.2,130.0,200000,0.02,0.09,0.20
15,String Theory,Piano Works,classical,33,0.28,0.18,0.22,0.90,-17.8,62.0,315000,0.82,0.03,0.09
16,Golden Hour,Quartz Sound,pop,44,0.77,0.70,0.60,0.10,-5.1,122.5,208000,0.00,0.07,0.14
17,Thunder Road,Riff Kings,rock,60,0.46,0.83,0.40,0.02,-4.5,145.0,225000,0.12,0.07,0.38
18,Velvet Sky,Sax Union,jazz,55,0.57,0.42,0.60,0.62,-9.0,97.0,305000,0.33,0.05,0.10
19,Neon Pulse,Techno Vault,electronic,90,0.85,0.93,0.78,0.03,-3.0,135.0,198000,0.01,0.11,0.23
20,Adagio,Violin Circle,classical,58,0.22,0.12,0.19,0.93,-19.0,58.0,330000,0.88,0.02,0.08
21,Sunrise,Alpha Waves,pop,68,0.70,0.63,0.53,0.14,-5.6,119.0,212000,0.00,0.06,0.12
22,Backroads,Fast Lane,rock,38,0.43,0.80,0.33,0.02,-4.3,148.0,228000,0.14,0.07,0.36
23,Moonlit Keys,Harmony Set,jazz,42,0.51,0.33,0.48,0.72,-10.5,88.0,285000,0.42,0.04,0.13
24,Pulse Wave,Ion Storm,electronic,47,0.90,0.97,0.82,0.01,-2.7,133.0,192000,0.01,0.12,0.26
25,Twilight,Keys Ensemble,classical,64,0.18,0.08,0.15,0.97,-21.0,53.0,345000,0.92,0.02,0.06
;
RUN;


DATA spotify_clean;
    SET spotify_raw;
    IF popularity ^= .;
RUN;

DATA spotify_clean;
    SET spotify_clean;
    IF popularity >= 60 THEN high_popularity = 1;
    ELSE high_popularity = 0;
RUN;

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
