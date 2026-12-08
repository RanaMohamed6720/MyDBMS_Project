#!/bin/bash

# args: value , datatype
# returns 0 if valid, 1 if invalid
function validate_input()
{
    val=$1
    dtype=$2

    # if the value is NULL, it's always valid (user skipped it)
    if [ "$val" == "NULL" ]
    then
        return 0
    fi

    case $dtype in
        "integer")
            if [[ "$val" =~ ^-?[0-9]+$ ]]
            then
                return 0
            else
                return 1
            fi
            ;;

        "decimal")
            if [[ "$val" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]
            then 
                return 0
            else
                return 1
            fi
            ;;

        text*)
            # extracting max length of string (text(50) -> 50)
            max_len=$(echo "$dtype" | sed 's/[^0-9]*//g')

            if [ ${#val} -le $max_len ]
            then
                return 0
            else 
                return 1
            fi
            ;;
    esac

}
# args: table_path, column index of primary key, primary key value
# return 0 if duplicate exists, 1 if unique
function check_duplicate_pk()
{
    table_path=$1
    col_index=$2
    pk_value=$3

    duplicate=1

    while read -r data_line
    do
        existing_pk=$(echo "$data_line" | cut -d: -f"$col_index")
        if [ "$existing_pk" == "$pk_value" ]
        then
            duplicate=0
            break
        fi
    done < "$table_path"
    return $duplicate
}
