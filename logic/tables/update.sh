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
    read -p "Do you want to add a WHERE condition? (y/n): " want_where

    where_condition=""

    if [[ "$want_where" == "y" || "$want_where" == "Y" ]]
    then
        parse_where_condition 

        # if the user pressed enter, treat as no WHERE
        if [ $? -eq 1 ]
        then
            echo "No WHERE condition. Updating ALL rows."
            where_condition=""
        else
            where_condition="$field_name $operator $value"
            echo "WHERE condition: $where_condition" 
        fi
    fi

    # prevent pk updates without where 
    if [ -z "$where_condition" ] && [ $updating_pk -eq 1 ]
    then
        echo ""
        echo "Error: updating the primary key requires a WHERE condition."
        echo "Otherwise, all rows would get the same PK value."
        read -p "Press Enter to return."
        return
    fi

    #find the column index for the WHERE field
    if [ -n "$where_condition" ]
    then
        get_column_index $field_name
        if [ $? -ne 0 ]
        then 
            echo "Column $field_name not found in table $selected_table."
            read -p "Press Enter to return."
            return
        fi
        where_col_index=$col_index
    fi
    data_file=tables/$selected_table.txt

    # duplicate primary key check
    # if the user is updating the primary key col 
    # and provides a where condition
    if [ $updating_pk -eq 1 ] && [ -n "$where_condition" ]
    then
        # find which set index has the pk
        pk_set_value=""
        typeset -i pk_set_index=-1
        typeset -i kk=0
        while [ $kk -lt $set_count ]
        do
            if [ ${set_indices[$kk]} -eq $((pk_index - 1)) ]
            then
                pk_new_value=${set_values[$kk]}
                break
            fi
            kk=$((kk+1))
        done

        if [ -n "$pk_new_value" ]
        then
            is_duplicate=0

            # scan every row in the data file
            while read -r data_line
            do
                # extract this row current pk
                existing_pk=$(echo "$data_line" | cut -d: -f"$pk_index")

                # extract this row's value for the WHERE column
                row_where_val=$(echo "$data_line" | cut -d: -f"$where_col_index")

                # does this row matches the where condition?
                # if yes, this row will be updated by awk
                # if no, this row will keep its current pk
                row_matches=0

                case "$operator" in
                    "=")
                        if [ "$row_where_val" == "$value" ]
                        then
                            row_matches=1
                        fi
                    ;;

                    ">")
                        if [ "$row_where_val" -gt "$value" ] 2>/dev/null
                        then
                            row_matches=1
                        fi
                    ;;

                    "<")
                        if [ "$row_where_val" -lt "$value" ] 2>/dev/null
                        then
                            row_matches=1
                        fi
                    ;;

                    ">=")
                        if [ "$row_where_val" -ge "$value" ] 2>/dev/null
                        then
                            row_matches=1
                        fi                   
                    ;;

                    "<=")
                        if [ "$row_where_val" -le "$value" ] 2>/dev/null
                        then
                            row_matches=1
                        fi                   
                    ;;
                esac

                if [ $row_matches -eq 0 ] && [ "$existing_pk" == "$pk_new_value" ]
                then
                    is_duplicate=1
                    break
                fi

            done < $data_file

            # if a duplicate was found, abort the update
            if [ $is_duplicate -eq 1 ]
            then
                echo ""
                echo "Cannot set primary key to $pk_new_value."
                echo "That value already exists."
                read -p "Press Enter to return."
                return
            fi

        fi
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
        # WHERE condition, filter rows
        awk -i inplace -F: -v col="$where_col_index" -v op="$operator" -v val="$value" \
        'BEGIN {OFS=":"}
        {
            is_match = 0
            if (op == "=")  { if ($col == val) is_match = 1 }
            if (op == ">")  { if ($col + 0 > val + 0)  is_match = 1 }
            if (op == "<")  { if ($col + 0 < val + 0)  is_match = 1 }
            if (op == ">=") { if ($col + 0 >= val + 0) is_match = 1 }
            if (op == "<=") { if ($col + 0 <= val + 0) is_match = 1 }

            if (is_match == 1) {
                '"$assignments"'
            }
            print $0
        }' $data_file
    fi

    echo ""
    echo "Update is applied."
    read -p "Press Enter to continue."




}