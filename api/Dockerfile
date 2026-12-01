#Start with the R plumber base image
FROM rstudio/plumber

#install some linux things and modify the shiny-server file;
RUN apt-get update -qq && apt-get install -y libssl-dev libcurl4-gnutls-dev libpng-dev pandoc

# install R packages required 
RUN R -e "install.packages(c('tidyverse', 'tidymodels', 'tree', 'ranger'))"

# copy the data to the image
COPY mxmh.RData mxmh.RData

# copy the app to the image
COPY plumber.R plumber.R

# select port
EXPOSE 8000

# run app
ENTRYPOINT ["R", "-e", \
"pr <- plumber::plumb('plumber.R'); pr$run(host='0.0.0.0', port=8000)"]
