#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

# Función para mostrar los servicios
show_services() {
    echo "~~~~~ MY SALON ~~~~~"
    echo -e "\nWelcome to My Salon, how can I help you?\n"
    # Obtener servicios desde la base de datos
    SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")
    echo "$SERVICES" | while IFS="|" read -r SERVICE_ID NAME; do
        echo "$SERVICE_ID) $NAME"
    done
}

# Bucle principal
MAIN_MENU() {
    show_services
    read SERVICE_ID_SELECTED
    # Verificar si el servicio existe
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;" | xargs)
    if [[ -z "$SERVICE_NAME" ]]; then
        echo -e "\nI could not find that service. What would you like today?"
        MAIN_MENU
    else
        # Pedir teléfono
        echo -e "\nWhat's your phone number?"
        read CUSTOMER_PHONE
        
        # Buscar cliente por teléfono
        CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE';" | xargs)
        
        if [[ -z "$CUSTOMER_NAME" ]]; then
            # Nuevo cliente: pedir nombre
            echo -e "\nI don't have a record for that phone number, what's your name?"
            read CUSTOMER_NAME
            # Insertar nuevo cliente
            INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
        fi
        
        # Obtener customer_id
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';" | xargs)
        
        # Pedir hora
        echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
        read SERVICE_TIME
        
        # Insertar cita
        INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
        
        # Mensaje de confirmación
        echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
}

MAIN_MENU