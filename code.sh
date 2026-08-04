#!/bin/bash

echo "SSH & Firewall Audit"

#login as a root?
if [[ $EUID -ne 0 ]]
then 
echo "Please login as a Root"
exit 1
fi

#check authorized key permission
echo "========== SSH Authorization ========="
echo 
for h in /home/* 
do 
usr=$(basename "$h")

k_f="$h/.ssh/authorized_keys"

#check if file exist
if [[ -f "$k_f" ]]
then 
per=$(stat -c "%a" "$k_f")  #stat gives all details of file and (%a,%A) only tells the permissions of that file
echo "User: $usr"
echo "File: $k_f"
echo "Permission: $per"

#secure permmission should be 600
if [[ "$per" == "600" ]]
then
echo "Status: OK"
else
echo "Warning!: Permission should be 600"
fi
echo
fi
done

#show listening ports
echo "==== Open Listening Ports ====="
# use ss modren replace of netstat
: '
-t = TCP
-u = UDP
-l = Listening sockets
-n = dont resolved names
-p = show process using port
'
ss -tulnp

echo "UFW Firewall"
echo 

if command -v ufw >/dev/null 2>&1   #command -v use to see is the ufw or any other service is installed or not
then 
ufw status verbose   #this will show all the firewall rules
else
echo "UFW is not installed!"
fi
echo "SSH Root login"
echo

rl=$(grep -iE '^PermitRootLogin' /etc/ssh/sshd_config) # i ignore casesensitive and E use extended regular expression more powerful search

#if line exist
if [[ -n "$rl" ]]
then 
echo "$rl"
#check root login is enable?
   if echo "$rl" | grep -qi "yes"     # -q give the 0 or 1, to show is it present or not
     then 
        echo "Warning!: Root login is ENABLED"
    else 
        echo "Root login is disables"
     fi
else
echo "PermitRootLogin not configured!"
fi

#check ssh password authentication
pa=$(grep -iE 'PasswordAuthentication' /etc/ssh/sshd_config)
if [[ -n "$pa" ]]
then 
echo "$pa"
if echo "$pa" | grep -qi "yes"
then 
echo "Warning: Password authentication is ENABLED"
else
echo "Password authentication is disabled"
fi
else
echo "PasswordAuthentication not configured"
fi

