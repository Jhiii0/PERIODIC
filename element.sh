#!/bin/bash

set -e

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

if [[ $1 =~ ^[0-9]+$ ]]; then
  CONDITION="e.atomic_number = $1"
else
  SEARCH_TERM=${1//\'/\'\'}
  CONDITION="LOWER(e.symbol) = LOWER('$SEARCH_TERM') OR LOWER(e.name) = LOWER('$SEARCH_TERM')"
fi

ELEMENT_INFO=$($PSQL "SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius FROM elements e JOIN properties p USING(atomic_number) JOIN types t USING(type_id) WHERE $CONDITION;")

if [[ -z $ELEMENT_INFO ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$ELEMENT_INFO"
CLEAN_MASS=$(echo "$MASS" | sed -E 's/(\.[0-9]*[1-9])0+$/\1/; s/\.0+$//')

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $CLEAN_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
