#!/bin/bash

# apply the update through awk
# requires: set_indices, set_values, set_count,
#           where_condition, where_col_index, operator, value

function apply_update
{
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
        awk -i inplace -F: -v col="$where_col_index" -v op="$operator" -v val="$value" -v dtype="$where_col_type" \
        'BEGIN {OFS=":"}
        {
            is_match = 0
            if (dtype == "integer" || dtype == "decimal") {
                if (op == "=")  { if ($col + 0 == val + 0) is_match = 1 }
                if (op == ">")  { if ($col + 0 > val + 0)  is_match = 1 }
                if (op == "<")  { if ($col + 0 < val + 0)  is_match = 1 }
                if (op == ">=") { if ($col + 0 >= val + 0) is_match = 1 }
                if (op == "<=") { if ($col + 0 <= val + 0) is_match = 1 }
            } else {
                if (op == "=")  { if ($col == val) is_match = 1 }
                if (op == ">")  { if ($col > val)  is_match = 1 }
                if (op == "<")  { if ($col < val)  is_match = 1 }
                if (op == ">=") { if ($col >= val) is_match = 1 }
                if (op == "<=") { if ($col <= val) is_match = 1 }
            }

            if (is_match == 1) {
                '"$assignments"'
            }
            print $0
        }' $data_file
    fi
}

function update_table
{
    clear
    echo "<o>-----------( Update Table )-----------<o>"

    # select the table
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

    # collect SET clauses
    get_set_clauses
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
    fi  

    # ask for WHERE condition
    get_where_condition
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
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

    # check for duplicate pk
    will_pk_conflict
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
    fi

    # apply the update 
    apply_update

    echo ""
    echo "Update is applied."
    read -p "Press Enter to continue."
}