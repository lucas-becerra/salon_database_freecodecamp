#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

# $PSQL "TRUNCATE customers, appointments RESTART IDENTITY" 

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo -e "Welcome to My Salon, how can I help you?\n"

echo "$($PSQL "SELECT * FROM services")" | sed 's/|/) /g'
read SERVICE_ID_SELECTED

# check if service_id exists
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

while [[ -z $SERVICE_NAME ]]
do
  echo "I could not find that service. What would you like today?"
  echo "$($PSQL "SELECT * FROM services")" | sed 's/|/) /g'
  read SERVICE_ID_SELECTED

  # check if service_id exists
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
done

echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

CUSTOMER_PHONE_DB=$($PSQL "SELECT phone FROM customers WHERE phone='$CUSTOMER_PHONE'")

# if the customer is not in the table
if [[ -z $CUSTOMER_PHONE_DB ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  INSERT_NAME_INTO_CUSTOMERS_TABLE=$($PSQL "INSERT INTO customers (name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE') ")
else
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE_DB'")
fi

echo -e "\nWhat time do you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

SERVICE_ID_SELECTED=$($PSQL "SELECT service_id FROM services WHERE name='$SERVICE_NAME'") 
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'")

INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."




