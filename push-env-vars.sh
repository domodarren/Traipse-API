#!/bin/bash
eb setenv `cat eb_env_vars.txt | tr '\n' ' '`
