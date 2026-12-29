Firewall en Windows
PS C:\Users\<usuario>> New-NetFirewallRule `
>>     -DisplayName "LAB-MGMT - ICMPv4 Echo Request desde Ubuntu" `
>>     -Direction Inbound `
>>     -Protocol ICMPv4 `
>>     -IcmpType 8 `
>>     -LocalAddress 172.16.10.1 `
>>     -RemoteAddress 172.16.10.2 `
>>     -Action Allow `
>>     -Profile Public


Name                          : {230dada6-c0be-4dfb-aa2d-841fcab8940b}
DisplayName                   : LAB-MGMT - ICMPv4 Echo Request desde Ubuntu
Description                   :
DisplayGroup                  :
Group                         :
Enabled                       : True
Profile                       : Public
Platform                      : {}
Direction                     : Inbound
Action                        : Allow
EdgeTraversalPolicy           : Block
LooseSourceMapping            : False
LocalOnlyMapping              : False
Owner                         :
PrimaryStatus                 : OK
Status                        : Se analizó la regla correctamente desde el almacén. (65536)
EnforcementStatus             : NotApplicable
PolicyStoreSource             : PersistentStore
PolicyStoreSourceType         : Local
RemoteDynamicKeywordAddresses : {}
PolicyAppId                   :
PackageFamilyName             :



PS C:\Users\<usuario>> Get-NetFirewallRule -DisplayName "LAB-MGMT - ICMPv4 Echo Request desde Ubuntu" |
>>     Format-List DisplayName, Enabled, Direction, Action, Profile


DisplayName : LAB-MGMT - ICMPv4 Echo Request desde Ubuntu
Enabled     : True
Direction   : Inbound
Action      : Allow
Profile     : Public



PS C:\Users\<usuario>> Get-NetFirewallRule -DisplayName "LAB-MGMT - ICMPv4 Echo Request desde Ubuntu" |
>>     Get-NetFirewallAddressFilter |
>>     Format-List LocalAddress, RemoteAddress


LocalAddress  : 172.16.10.1
RemoteAddress : 172.16.10.2

Ping desde la VM

administrador@lab-aio:~$ ping -c 4 172.16.10.1
PING 172.16.10.1 (172.16.10.1) 56(84) bytes of data.
64 bytes from 172.16.10.1: icmp_seq=1 ttl=128 time=0.323 ms
64 bytes from 172.16.10.1: icmp_seq=2 ttl=128 time=0.618 ms
64 bytes from 172.16.10.1: icmp_seq=3 ttl=128 time=0.665 ms
64 bytes from 172.16.10.1: icmp_seq=4 ttl=128 time=0.648 ms

--- 172.16.10.1 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3096ms
rtt min/avg/max/mdev = 0.323/0.563/0.665/0.139 ms