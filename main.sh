#!/bin/bash


# setup and sourcing
# strip the filename to get the folder path
script_folder=$(dirname "$0")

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

source ./logic/tables/list_tables.sh
source ./logic/tables/create_table.sh
source ./logic/tables/insert.sh
source ./logic/tables/select.sh
source ./logic/tables/update.sh
source ./logic/tables/delete.sh
source ./logic/tables/drop_table.sh


function main_screen()
{
		while true
		do 	
			print_menu "main"
			read -p "Enter your choice: " choice
			case $choice in 
			1) 
				create_database
			;; 
			2) 
				list_databases
				read -p "Press enter to return to main menu.."
                                continue
			;;
			3) 
				connect_database 
				if [ $? -eq 1 ]
				then
					read -p "Press enter to return to main menu.."
					continue
				else
					while true
					do
						print_menu "db_operations" $connected_database
						read -p "Enter your choice (-1 to return to main menu): " db_op
						case $db_op in

						1) # create table
							
							create_table $connected_database
							if [ $? -eq 1 ]
							then 
								continue 
							fi
						;;
						2) # list tables
							list_tables
							read -p "Press enter to return to continue.."
                                        	;;
						3) # drop table
							drop_table
							read -p "Press enter to return to continue.."
						;;
						4) 
							insert_into_table $connected_database
						;;
						5) # select from table
						;;
						6) # delete from table
						;;
						7) # update table
						;;
						-1) # return to main directory
							cd $SCRIPT_DIR	
							break
						;;
						*)
							 read -p "Invalid option. Press enter to try again.."
						 	
						esac
					done	
						 

				
				fi
			;;
			4) 	drop_database
				read -p "Press enter to return to main menu.."
                                continue
				
			;;
			esac
		done
}

main_screen

