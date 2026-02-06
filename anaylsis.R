install.packages(c("DBI", "RPostgres", "dplyr", "tidyr"))
library(DBI)
library(RPostgres)
library(dplyr)
library(tidyr)

# Connect to Postgres
con <- dbConnect(
  RPostgres::Postgres(),
  dbname = "movie_ratings",
  host = "localhost",
  port = 5432,
  user = "postgres"
)

# Pull ratings from SQL
ratings_long <- dbGetQuery(con, "
  SELECT u.name, m.title, r.rating
  FROM ratings r
  JOIN users u  ON r.user_id = u.user_id
  JOIN movies m ON r.movie_id = m.movie_id;
")

dbDisconnect(con)

ratings_long
# Get full list of users and movies from the DB output
all_users <- unique(ratings_long$name)
all_movies <- unique(ratings_long$title)

# Create every possible user-movie pair
full_grid <- expand.grid(
  name = all_users,
  title = all_movies,
  stringsAsFactors = FALSE
)

# Join your real ratings onto the full grid
ratings_full <- full_grid %>%
  left_join(ratings_long, by = c("name", "title")) %>%
  arrange(name, title)

ratings_full
# ---- Missing ratings demo (force NA values) ----

all_users  <- unique(ratings_long$name)
all_movies <- unique(ratings_long$title)

full_grid <- expand.grid(
  name  = all_users,
  title = all_movies,
  stringsAsFactors = FALSE
)

ratings_full <- merge(
  full_grid,
  ratings_long,
  by = c("name", "title"),
  all.x = TRUE
)

ratings_full <- ratings_full[order(ratings_full$name, ratings_full$title), ]

ratings_full
movie_summary <- aggregate(
  rating ~ title,
  data = ratings_full,
  FUN = function(x) c(
    n_ratings = sum(!is.na(x)),
    avg_rating = mean(x, na.rm = TRUE)
  )
)

movie_summary

