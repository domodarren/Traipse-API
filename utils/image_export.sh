#!/bin/bash

for stop in `python get_stop_ids.py < $1`; do 
    id=`echo $stop | cut -d'|' -f1`
    path=`echo $stop | cut -d'|' -f2`
    mkdir -p image_export/$id/pictures
    mkdir -p image_export/$id/completed_pictures
    aws --profile eb-cli s3 sync s3://traipse/locations/pictures/000/${path}/original/ ./image_export/$id/pictures/
    aws --profile eb-cli s3 sync s3://traipse/locations/completed_pictures/000/${path}/original/ ./image_export/$id/completed_pictures/
done
