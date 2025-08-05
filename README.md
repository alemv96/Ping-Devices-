This powershell script will serve as a template to ping your devices when you are onsite. 
- This script will find your devices on each VLAN, and it will PING them to make sure they are connected to our network.
* Make sure you fill your XML file aand type all your devices' names, IP scheme with "XXX.YYY" as two of the octets. For example:
  Let's say you have CLNTs PCs, which IP scheme is always going to be 192 for the first octet and 20 for the last one; you will have to change your IP in the
  XML file to look as follows : <IP>192.XXX.YYY.20</IP>
