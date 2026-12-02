#!/bin/bash


# setup and sourcing
# getting the path of the current script
script_path="${BASH_SOURCE[0]}"

# strip the filename to get the folder path
script_folder=$(dirname "$script_path")

cd "$script_folder"
SCRIPT_DIR=$(pwd)

cd "$SCRIPT_DIR"

# sourcing utils scripts
source ./utils/colors.sh
source ./utils/print.sh
source ./utils/err_handling.sh

# sourcing logic scripts
source ./logic/db/create_db.sh
source ./logic/db/list_db.sh
source ./logic/db/connect_db.sh
source ./logic/db/drop_db.sh

source ./logic/tables/create_table.sh
source ./logic/tables/insert.sh
source ./logic/tables/select.sh
source ./logic/tables/update.sh
source ./logic/tables/delete.sh
source ./logic/tables/drop_table.sh


function main_screen()
{
 


}

main_screen

