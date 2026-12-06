#!/bin/bash

function list_databases()
{
    clear
    # check if databases folder is empty
    if [ -z "`ls databases`" ]
    then
        echo "No databases found."
    else
        echo "<o>-----------( Existing Databases )-----------<o>"
        echo ""

        ls -F databases/ | grep "/" | sed 's/\///'
        echo ""
        echo "<o>-------------------------------------------<o>"
    fi
}

