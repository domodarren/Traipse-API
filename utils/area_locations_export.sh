#!/bin/bash
# 
# this expects PGUSER and PGPASSWORD to be set in the environment, and a tunnel to
# your DB set up on localhost:5432. 
#
# area ID is the first arg

area_id=$1

psql postgres://localhost:5432/postgres -c "COPY (select * from locations join area_locations on locations.id = area_locations.location_id and area_id = '$area_id') TO STDOUT CSV HEADER;" 
