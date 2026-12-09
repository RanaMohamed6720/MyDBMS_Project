#!/bin/bash

# return 0 when database dropped successfully
# return 1 otherwise

function drop_database
{
	clear
        # Save list databases names in array database
        databases=($(ls databases 2> /dev/null))

        if [ ${#databases[*]} -eq 0 ]
        then
                echo "No databases exist."
                return 1
        fi

        echo "<o>-----------( Drop Database )-----------<o>"

        PS3="Choose a database to drop, enter a number (1-${#databases[*]}) or -1 to return to main menu: ";

        select choice in ${databases[*]}
        do
                # check if input choice is not a number
                if [[ ! $REPLY =~ ^[0-9]+$ && $REPLY != -1 ]]
                then
                        echo "Invalid option, Please try again."
                        continue
                fi

                # If user entered -1, return 1
                if [ $REPLY -eq -1 ]
                then
                        return 1
                fi


                # check if user enters a valid input choice
                if [ $REPLY -ge 1 -a $REPLY -le ${#databases[*]} ]
                then
                        read -p "Are you sure you want to drop database $choice? [y/n]: " input
                        case $input in
                        [Yy]|[Yy][Ee][Ss])
                                # delete database by rm -r
                                rm -r "databases/$choice" 2> /dev/null
                                if [ $? -eq 0 ]
                                then
                                        echo "Database $choice dropped successfully"
                                        return 0
                                else
                                        echo "Failed to drop database $choice"
                                        return 1
                                fi
                        ;;
                        [Nn]|[Nn][Oo])
                                echo "Drop operation cancelled"
                                return 1
                        ;;
                        *)
                                echo "Invalid Option. Try again.."
                                continue
                        ;;
                        esac
                else
                        echo "Invalid choice number."
                fi
        done
}



