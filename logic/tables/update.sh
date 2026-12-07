#!/bin/bash

function update_table
{
    clear
    echo "<o>-----------( Update Table )-----------<o>"

    # it will set the selected_table, primary_key_name, pk_index
    get_table_info

    # if the return of the get_table_info func is 1 (no table exist) then exist
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
    fi

    # read cols names and types into arrays
    col_names=()
    col_types=()

    typeset -i arr_index=0

    for line in $(cat metadata/$selected_table.txt)
    do
        if [[ "$line" == PRIMARY_KEY* ]]
        then
            continue
        fi

        col_names[$arr_index]=$(echo "$line" | cut -d: -f1)
        col_types[$arr_index]=$(echo "$line" | cut -d: -f2)

        ((arr_index++))
    done

    # collect SET clauses using select menu
    set_indices=()
    set_values=()
    typeset -i set_count=0
    typeset -i updating_pk=0 
    
    while true
    do
        echo ""
        echo "Choose a column to SET: "
        PS3="Enter column number (or -1 to finish): "

        select target_col in "${col_names[@]}"
        do
            # if user typed -1, break out of both select and while
            if [ "$REPLY" -eq -1 ]
            then
                break 2
            fi

            # valid col choice
            if [ -n "$target_col" ]
            then
                break
            else
                echo "Invalid choice. Try again."
            fi
        done

        # find the index of the chosen col which is REPLY value -1
        target_index=$((REPLY - 1))

        # prompt for new value and validate
        valid_value=0
        while [ $valid_value -eq 0 ]
        do
            read -p "Enter new value for $target_col (${col_types[$target_index]}): " new_value

            if [ -z "$new_value" ] && [ "$target_col" == "$primary_key_name" ]
            then
                echo "Primary key $primary_key_name cannot be empty."
                continue
            fi

            validate_input "$new_value" ${col_types[$target_index]}
            if [ $? -eq 0 ]
            then
                valid_value=1
            else
                echo "Invalid input for datatype ${col_types[$target_index]}."
            fi
        done

        # handling duplication column selection, last value wins
        existing_set=0
        typeset -i j=0

        while [ $j -lt $set_count ]
        do
            if [ ${set_indices[$j]} -eq $target_index ]
            then
                set_values[$j]="$new_value"
                existing_set=1
                echo "Column $target_col updated again. Last value will be used."
                break
            fi
            j=$((j + 1))
        done

        if [ $existing_set -eq 0 ]
        then
            set_indices[$set_count]=$target_index
            set_values[$set_count]="$new_value"
            set_count=$((set_count + 1))
            echo "SET $target_col = $new_value"
        fi

        # mark if pk is being updated 
        if [ "$target_col" == "$primary_key_name" ]
        then
            updating_pk=1
        fi

    done

    if [ $set_count -eq 0 ]
    then
        echo "No columns selected for update. Operation cancelled."
        read -p "Press Enter to return."
        return
    fi

    # ask for WHERE condition
    echo ""
    echo "Enter WHERE condition (example: age > 25)."
    echo "Leave empty to update ALL rows."
    read -p "WHERE: " where_condition

    # prevent pk updates without where 
    if [ -z "$where_condition" ] && [ $updating_pk -eq 1 ]
    then
        echo ""
        echo "Error: updating the primary key requires a WHERE condition."
        echo "Otherwise, all rows would get the same PK value."
        read -p "Press Enter to return."
        return
    fi

    # apply the update
    data_file=tables/$selected_table.txt
    
    # building awk script dynamically
    # we create a list of assignments like: $2="mayar"; $3="rana"
    assignments=""
    typeset -i k=0
    while [ $k -lt $set_count ]
    do
        i=$(( ${set_indices[$k]} + 1 )) # because awk is 1 based indexed
        val="${set_values[$k]}"
        assignments="$assignments \$$i=\"$val\";"
        k=$((k+1))
    done

    # we use awk with these options
    # -i inplace to edit the file in place
    # and set the output field separator variable to be : OFS=":"
    if [ -z "$where_condition" ]
    then
        # no where so update all rows 
        awk -i inplace -F: 'BEGIN { OFS=":" } { '"$assignments"' print $0 }' $data_file
    else
        echo "just a placeholder :)"
        ############ placeholder till string parsing is implemented
    fi

    echo ""
    echo "Update is applied."
    read -p "Press Enter to continue."




}