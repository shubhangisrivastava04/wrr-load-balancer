# AWK script to count received packets per server
BEGIN {s1=0; s2=0; s3=0;}
/r/ && /tcp/ {
  if ($3 == "2") s1++;
  else if ($3 == "3") s2++;
  else if ($3 == "4") s3++;
}
END {
  print "Server 1 packets: " s1;
  print "Server 2 packets: " s2;
  print "Server 3 packets: " s3;
}
