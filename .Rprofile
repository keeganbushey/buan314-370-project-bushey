# Keep everything renv stores inside this project folder (owner's rule:
# create nothing outside the project). renv installs the exact package
# versions listed in renv.lock into renv/library/, which Git ignores.
Sys.setenv(RENV_PATHS_ROOT = file.path(getwd(), "renv", "root"),
           RENV_CONFIG_SANDBOX_ENABLED = "FALSE",
           RENV_CONFIG_CACHE_ENABLED = "FALSE")
source("renv/activate.R")
