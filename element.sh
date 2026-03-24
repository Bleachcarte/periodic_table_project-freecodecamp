#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"
ELEMENTOR(){
  if [[ ! $1 ]]
  then
    echo "Please provide an element as an argument."
  else
    INPUT="$1"
    if [[ ! $INPUT =~ ^[0-9]+$ ]]
    then
      ELEMENT=$($PSQL"SELECT * FROM elements WHERE symbol='$INPUT' OR name='$INPUT'")
    else
      ELEMENT=$($PSQL"SELECT * FROM elements WHERE atomic_number=$INPUT")
    fi
    if [[ -z $ELEMENT ]]
    then
     echo "I could not find that element in the database."
    else
      echo $ELEMENT | while IFS='|' read ATOMIC_NUMBER SYMBOL NAME
      do
        PROPERTIES=$($PSQL"SELECT p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius, t.type FROM properties AS p LEFT JOIN types AS t ON p.type_id= t.type_id WHERE p.atomic_number=$ATOMIC_NUMBER")
        echo $PROPERTIES |while IFS='|' read ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE
        do
          echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
        done
      done
    fi
  fi
}
ELEMENTOR "$1"