#!/bin/bash

# return 0 when connected to database successfully
# return 1 when no databases exist or when user request return

function connect_database
{
	clear
        # Save list databases names in array database
        databases=($(ls databases 2> /dev/null))
        
	if [ ${#databases[*]} -eq 0 ]
        then
                echo "No databases exist."
                return 1
        fi

	echo "<o>-------( Connect to Database )-------<o>"

        PS3="Choose a database, enter a number (1-${#databases[*]}) or -1 to return to main menu: "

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
                        # connect to database by cd
                        cd databases/$choice
	
			# global variable
			connected_database=$choice
                        clear
                        return 0

                else
                        echo "Invalid choice number."
                fi
        done
}
