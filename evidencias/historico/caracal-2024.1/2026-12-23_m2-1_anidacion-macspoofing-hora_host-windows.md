PS C:\Users\<usuario>> Get-VMProcessor 00-os-ubuntu2404-aio

VMName               Count CompatibilityForMigrationEnabled CompatibilityForOlderOperatingSystemsEnab
                                                            led
------               ----- -------------------------------- -----------------------------------------
00-os-ubuntu2404-aio 10    False                            False


PS C:\Users\<usuario>> Get-VMNetworkAdapter 00-os-ubuntu2404-aio

Name             IsManagementOs VMName               SwitchName   MacAddress   Status IPAddresses
----             -------------- ------               ----------   ----------   ------ -----------
Adaptador de red False          00-os-ubuntu2404-aio lab-mgmt     00155D00E103        {}
Adaptador de red False          00-os-ubuntu2404-aio lab-provider 00155D00E104        {}
PS C:\Users\<usuario>> Get-VMIntegrationService 00-os-ubuntu2404-aio

VMName               Name                             Enabled PrimaryStatusDescription SecondaryStatu
                                                                                       sDescription
------               ----                             ------- ------------------------ --------------
00-os-ubuntu2404-aio Interfaz de servicio invitado    False
00-os-ubuntu2404-aio Latido                           True
00-os-ubuntu2404-aio Intercambio de pares clave-valor True
00-os-ubuntu2404-aio Cierre                           True
00-os-ubuntu2404-aio Sincronización de hora           False
00-os-ubuntu2404-aio VSS                              True


PS C:\Users\<usuario>> Get-VMMemory 00-os-ubuntu2404-aio

VMName               DynamicMemoryEnabled Minimum(M) Startup(M) Maximum(M)
------               -------------------- ---------- ---------- ----------
00-os-ubuntu2404-aio False                512        32768      1048576