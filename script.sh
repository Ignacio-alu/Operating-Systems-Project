#!/bin/bash
#Checking if the input are one two parameters
if [ $# -ne 1 ] && [ $# -ne 2 ]
then
echo "Incorrect number of parameters. Execution ended. "
exit
fi

if [ ! -f  $1 ] || [ ! -s  $1 ]
then
echo "The file is not regular, is empty, or does not have read permissions. End "
exit
fi

#Show the 5 services with the most lines in the log, ordered by frequency. Output format: Service, Total
option1(){
services=($(tail -n +2 $1|cut -d';' -f3 | sort -u))
for service in "${services[@]}"
do
    echo "$service,$(grep -c "$service" "$1")"
done > data2
sort -t, -rn -k2 data2|head -n 5

}

#Show the full connection history of a specific user (second parameter), including temporal analysis. 
#Must list: date, time, IP, service, connection type (success/failure), and show statistics like total connections, 
#different days of activity, and first/last access.
option2(){
if [ $# -ne 2 ]
        then
        echo "User not provided. Execution ended"
        exit
fi

users=($(cut -d';' -f5 $1))
found=false
for user in "${users[@]}"
do
	if [ "$2" == "$user" ]
	then 
	found=true
	break
	fi
done
if [ "$found" == false ]
then
echo "Not valid user"
exit
fi


echo "Connection history for "$2""
echo "date;time;service;IP;connectionType"
grep ";"$2";" $1|cut -d';' -f 1,2,3,6>data1
connection=($(grep ";"$2";" $1 |cut -d';' -f7|cut -d" " -f1))

for connect in "${connection[@]}"
do
    if [[ $connect =~ ^Accepted ]]
	then
        echo "SUCCESS"
    elif [[ $connect =~ ^Failed ]]
	then
        echo "FAILED"
    else
        echo "$connect"
    fi
done > data2
paste -d';' data1 data2


echo "Statistics for "$2""
grep ";"$2";" $1 > b2
echo "Total connections:" $(grep ";"$2";" -c $1)
echo "Days of  activity:" $(cut -d';' -f1 b2| sort -u | wc -l)" ("$(grep ";"$2";" $1|cut -d';' -f1|sort -u|sort -M)")"
echo "First Access:" $(cut -d';' -f 1,2 b2|sort -t';' -k1 -M|head -n 1 )
echo "Last Access:" $(cut -d';' -f 1,2 b2 |sort -t';' -k1 -Mr|head -n 1 )
echo "IPs used:" $(cut -d';' -f6 b2 | grep -v '-' | sort -u)

} 

#Temporal analysis of failed attempts. List IPs that have more than 3 failed attempts, showing for each:
#total attempts, attack date range (first and last date), different days attacked, and target users. 
#Output: IP, Attempts, FirstDate, LastDate, DifferentDays, Users
option3(){

awk -F';' 'BEGIN{OFS= ";"; print "IP;Attempts;FistDate;LastDate;DifferentDay;User"}
/Failed/ {
attempt[$6]++
user[$6]=$5
LastDate[$6]=$1


Days[$6]=Days[$6] $1 " "

 if(!( $6 in FirstDate )){
	FirstDate[$6]=$1
    }
 }
END{
	for (i in attempt){
		if(attempt[i]>=3){
		print i, attempt[i],FirstDate[i],LastDate[i],Days[i], user[i]
		}
	   }
	}' $1


}

#- Total connection attempts (success vs failures)
#- Complete temporal activity range (first and last date)
#- Different days appeared
#- Services attempted to connect to
#- Temporal evolution (attempts per day)
option4(){
if [ $# -ne 2 ]
then 
echo "You must provide an IP"
exit
fi

awk -F';' -v ip=$2  'BEGIN{found=0}
{
if (ip == $6){found=1}
}END{if (found != 1) {
	print "IP not provided"
	exit
	}
}' $1

awk -F';' -v IP="$2"  'BEGIN {n=0;succ=0;fail=0;firstDay="";lastDate=""}
{
if ($6 == IP){
days[$1]++
if ($7 ~ /Failed/){
fail++
}else{succ++}
if (!($1 in daysBoolean)){
	daysBoolean[$1] = 1
	dayCount++ }
if (firstDay == "") firstDay = $1 " " $2

lastDate = $1 " " $2
service[$3]++
n++

month = substr($1,1,3)
if (!(month in months)) {
	months[month] = 1
       	monthCount++
	}
    }
}
END {
    print "Analysing IP: " IP
    print "Full statistics:"
    print "- Total attempts: "n
    print "- Success: "succ "|Failure: "fail
    print "- Temporal range: " firstDay "-" lastDate
    print "- Days active: " dayCount
    printf "- Services: "
    for(i in service){printf "%s (%d attempts)  ",i,service[i] }
    print "\n\nDaily evolution: "
	for(i in days){
	if(days[i]>1){
	print i": " days[i]" attempts"
	}else{print i": " days[i]" attempt"}
	}
    printf "This IP shows a persistent attack pattern over %d ",monthCount 
    if(monthCount>1){printf "months\n"}else{printf "month\n"}
}' $1

}


while true
do
echo "Option 1"
echo "Option 2"
echo "Option 3"
echo "Option 4"
read answer
case $answer in
        1|[Oo]ne|top) option1 $1; break;;
        2|[Tt]wo|user) option2 $1 $2; break;;
        3|[Tt]hree|tries) option3 $1; break;;
        4|[Ff]our|stats) option4 $1 $2; break;;
        *) echo "Please input a valid option";;
esac
done
