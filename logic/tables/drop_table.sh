#!/bin/bash

function drop_table
{

        tables=($(ls tables))

        # if list is empty, return 1
        if [ ${#tables[*]} -eq 0 ]
        then
                echo "No tables exist for this database."
                return 1
        fi

	echo ""
        echo "<o>-----------( Drop Table )-----------<o>"
        
	for i in ${!tables[*]}
        do
                tables[$i]=$( echo ${tables[$i]} |  sed 's/\.txt$//')
        done

	echo ""	
        PS3="Choose a table to drop, enter a number (1-${#tables[*]}) or -1 to return: ";

        select choice in ${tables[*]}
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
                if [ $REPLY -ge 1 -a $REPLY -le ${#tables[*]} ]
                then
                        read -p "Are you sure you want to drop table $choice? [y/n]: " input
                        case $input in
                        [Yy]|[Yy][Ee][Ss])
                                
				# delete file from tables &  metadata driectories
                                rm "tables/$choice.txt"

                                if [ $? -eq 0 ]
                                then
                                        rm "metadata/$choice.txt"
                                        if [ $? -eq 0 ]
                                        then
                                                echo "Table $choice dropped successfully"
                                                return 0
                                        else
                                                echo "Failed to delete table $choice  metadata."
                                                return 1
                                        fi
                                else
                                        echo "Failed to delete table $choice data."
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

