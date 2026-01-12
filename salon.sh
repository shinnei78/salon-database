#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # 1. Tampilkan daftar layanan
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # 2. Minta input service_id
  read SERVICE_ID_SELECTED

  # Cek apakah service valid (ada di database)
  SERVICE_NAME_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  # Jika service tidak ditemukan
  if [[ -z $SERVICE_NAME_SELECTED ]]
  then
    # Kembali ke menu utama dengan pesan error
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # 3. Minta nomor telepon
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    # Cek apakah customer sudah ada
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

    # Jika customer belum ada (hasil kosong)
    if [[ -z $CUSTOMER_NAME ]]
    then
      # Minta nama customer baru
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      # Masukkan customer baru ke database
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    fi

    # Dapatkan customer_id (baik baru maupun lama)
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

    # Format nama customer (menghilangkan spasi ekstra dari output SQL)
    CUSTOMER_NAME_FORMATTED=$(echo $CUSTOMER_NAME | sed 's/ |/"/')
    SERVICE_NAME_FORMATTED=$(echo $SERVICE_NAME_SELECTED | sed 's/ |/"/')

    # 4. Minta waktu janji temu
    echo -e "\nWhat time would you like your $SERVICE_NAME_FORMATTED, $CUSTOMER_NAME_FORMATTED?"
    read SERVICE_TIME

    # Masukkan data ke tabel appointments
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

    # 5. Output pesan final
    echo -e "\nI have put you down for a $SERVICE_NAME_FORMATTED at $SERVICE_TIME, $CUSTOMER_NAME_FORMATTED."
  fi
}

MAIN_MENU