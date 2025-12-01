#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  SERVICE_SELECTION=$($PSQL "SELECT * FROM services;")
  echo "$SERVICE_SELECTION" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  read SERVICE_ID_SELECTED
  # if not a number
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    # send to main menu
    MAIN_MENU "That is not a valid service number."
  else
    AVAILABLE_SERVICE=$($PSQL "SELECT * FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    # if service does not exist
    if [[ -z $AVAILABLE_SERVICE ]]
    then
      MAIN_MENU "I could not find that service. What would you like today?"
    else
    SERVICE_MENU
    fi  
  fi


}

SERVICE_MENU() {
  # get customer info
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")

  # if customer doesn't exist
  if [[ -z $CUSTOMER_NAME ]]
  then
    # get new customer name
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME 

    # insert new customer
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")

  fi 

  # get customer_id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")

  echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"

  read SERVICE_TIME

  # valid formats: HH:MM  or  HHam/HHpm/HHnn
  # if format not valid
  if [[ ! $SERVICE_TIME =~ ^[0-9]{1,2}:[0-9]{2}$ && ! $SERVICE_TIME =~ ^[0-9]{1,2}(am|pm|nn)$ ]]
  then
    echo -e "\nInvalid time format. Use HH:MM, HHam, HHpm, or HHnn."
  else
    # now SERVICE_TIME is guaranteed valid
    INSERT_SERVICE_TIME=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi

}

MAIN_MENU "Welcome to My Salon, how can I help you?\n"
