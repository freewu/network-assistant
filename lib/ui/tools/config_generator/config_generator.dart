/// 网络设备配置生成器的数据与生成逻辑（纯 Dart）。
library;

/// 设备型号。
const List<({String key, String labelKey})> kConfigDevices = [
  (key: 'cisco-router', labelKey: 'devCiscoRouter'),
  (key: 'cisco-switch', labelKey: 'devCiscoSwitch'),
  (key: 'huawei-router', labelKey: 'devHuaweiRouter'),
  (key: 'huawei-switch', labelKey: 'devHuaweiSwitch'),
  (key: 'h3c-switch', labelKey: 'devH3cSwitch'),
];

/// 配置类型。
const List<({String key, String labelKey})> kConfigTypes = [
  (key: 'basic', labelKey: 'cfgBasic'),
  (key: 'vlan', labelKey: 'cfgVlan'),
  (key: 'ospf', labelKey: 'cfgOspf'),
  (key: 'bgp', labelKey: 'cfgBgp'),
  (key: 'acl', labelKey: 'cfgAcl'),
  (key: 'nat', labelKey: 'cfgNat'),
];

/// 由设备型号推导厂商。
String configVendorOf(String device) {
  if (device.startsWith('cisco')) return 'cisco';
  if (device.startsWith('huawei')) return 'huawei';
  return 'h3c';
}

/// 是否为交换机。
bool isConfigSwitch(String device) => device.endsWith('-switch');

/// 清洗主机名：仅保留字母、数字、- _ .。
String sanitizeHostname(String input, [String? device]) {
  final cleaned = input.trim().replaceAll(RegExp(r'[^A-Za-z0-9\-_.]'), '');
  if (cleaned.isNotEmpty) return cleaned;
  return device != null && isConfigSwitch(device) ? 'SW1' : 'R1';
}

const String _ciscoBasicSwitch = '''spanning-tree mode rapid-pvst
!
vlan 10
 name Users
vlan 20
 name Servers
vlan 99
 name Management
!
interface GigabitEthernet0/1
 switchport mode trunk
 switchport trunk allowed vlan 10,20,99
!
interface range GigabitEthernet0/2 - 23
 switchport mode access
 switchport access vlan 10
 spanning-tree portfast
!
interface Vlan99
 ip address 192.168.99.11 255.255.255.0
 no shutdown
!
ip default-gateway 192.168.99.1
!
end''';

const String _ciscoBasicRouter = '''service password-encryption
no ip domain-lookup
!
interface GigabitEthernet0/0
 description LAN
 ip address 192.168.1.1 255.255.255.0
 no shutdown
!
interface GigabitEthernet0/1
 description WAN
 ip address 203.0.113.2 255.255.255.252
 no shutdown
!
ip route 0.0.0.0 0.0.0.0 203.0.113.1
!
line con 0
 logging synchronous
line vty 0 4
 login local
 transport input ssh
!
end''';

const String _ciscoVlanSwitch = '''vlan 10
 name Users
vlan 20
 name Servers
vlan 99
 name Management
!
interface GigabitEthernet0/1
 switchport mode trunk
 switchport trunk allowed vlan 10,20,99
!
interface GigabitEthernet0/2
 switchport mode access
 switchport access vlan 10
!
end''';

const String _ciscoVlanRouter = '''! 单臂路由: 每个 VLAN 一个子接口
interface GigabitEthernet0/0
 no shutdown
!
interface GigabitEthernet0/0.10
 encapsulation dot1Q 10
 ip address 192.168.10.1 255.255.255.0
!
interface GigabitEthernet0/0.20
 encapsulation dot1Q 20
 ip address 192.168.20.1 255.255.255.0
!
end''';

const String _ciscoOspf = '''router ospf 1
 router-id 1.1.1.1
 network 192.168.1.0 0.0.0.255 area 0
 network 203.0.113.0 0.0.0.3 area 0
 passive-interface GigabitEthernet0/0
!
end''';

const String _ciscoBgp = '''router bgp 65001
 bgp router-id 1.1.1.1
 neighbor 203.0.113.1 remote-as 65000
 network 192.168.1.0 mask 255.255.255.0
 !
 address-family ipv4 unicast
  neighbor 203.0.113.1 activate
 exit-address-family
!
end''';

const String _ciscoAcl = '''ip access-list extended ACL-MGMT-IN
 permit tcp 192.168.99.0 0.0.0.255 any eq 22
 deny ip any any log
!
interface GigabitEthernet0/1
 ip access-group ACL-MGMT-IN in
!
end''';

const String _ciscoNat = '''interface GigabitEthernet0/0
 ip nat inside
interface GigabitEthernet0/1
 ip nat outside
!
ip access-list standard NAT-INSIDE
 permit 192.168.1.0 0.0.0.255
!
ip nat inside source list NAT-INSIDE interface GigabitEthernet0/1 overload
!
end''';

const String _huaweiBasicSwitch = '''vlan batch 10 20 99
#
interface GigabitEthernet0/0/1
 port link-type trunk
 port trunk allow-pass vlan 10 20 99
#
interface GigabitEthernet0/0/2
 port link-type access
 port default vlan 10
 stp edged-port enable
#
interface Vlanif99
 ip address 192.168.99.11 255.255.255.0
#
ip route-static 0.0.0.0 0.0.0.0 192.168.99.1
#''';

const String _huaweiBasicRouter = '''undo info-center enable
#
interface GigabitEthernet0/0/0
 description LAN
 ip address 192.168.1.1 255.255.255.0
#
interface GigabitEthernet0/0/1
 description WAN
 ip address 203.0.113.2 255.255.255.252
#
ip route-static 0.0.0.0 0.0.0.0 203.0.113.1
#
user-interface console 0
 history-command max-size 20
#
user-interface vty 0 4
 authentication-mode aaa
 protocol inbound ssh
#
aaa
 local-user admin password irreversible-cipher ChangeMe@123
 local-user admin privilege level 15
 local-user admin service-type ssh
#
stelnet server enable
ssh user admin
ssh user admin authentication-type password
ssh user admin service-type stelnet
#''';

const String _huaweiVlanSwitch = '''vlan batch 10 20 99
#
vlan 10
 description Users
vlan 20
 description Servers
vlan 99
 description Management
#
interface GigabitEthernet0/0/1
 port link-type trunk
 port trunk allow-pass vlan 10 20 99
#
interface GigabitEthernet0/0/2
 port link-type access
 port default vlan 10
#
interface Vlanif99
 ip address 192.168.99.11 255.255.255.0
#''';

const String _huaweiVlanRouter = '''! 单臂路由: 每个 VLAN 一个子接口
interface GigabitEthernet0/0/0
#
interface GigabitEthernet0/0/0.10
 dot1q termination vid 10
 ip address 192.168.10.1 255.255.255.0
 arp broadcast enable
#
interface GigabitEthernet0/0/0.20
 dot1q termination vid 20
 ip address 192.168.20.1 255.255.255.0
 arp broadcast enable
#''';

const String _huaweiOspf = '''ospf 1 router-id 1.1.1.1
 area 0.0.0.0
  network 192.168.1.0 0.0.0.255
  network 203.0.113.0 0.0.0.3
 #
 silent-interface GigabitEthernet0/0/0
#''';

const String _huaweiBgp = '''bgp 65001
 router-id 1.1.1.1
 peer 203.0.113.1 as-number 65000
 #
 ipv4-family unicast
  network 192.168.1.0 255.255.255.0
  peer 203.0.113.1 enable
 #
#''';

const String _huaweiAcl = '''acl 3000
 rule 5 permit tcp source 192.168.99.0 0.0.0.255 destination-port eq 22
 rule 10 deny ip
#
interface GigabitEthernet0/0/1
 traffic-filter inbound acl 3000
#''';

const String _huaweiNat = '''acl 2000
 rule 5 permit source 192.168.1.0 0.0.0.255
#
interface GigabitEthernet0/0/0
 nat outbound 2000
#
interface GigabitEthernet0/0/1
 nat server protocol tcp global current-interface 8080 inside 192.168.1.100 80
#''';

const String _h3cBasicSwitch = '''vlan 10
 name Users
vlan 20
 name Servers
vlan 99
 name Management
#
interface GigabitEthernet1/0/1
 port link-type trunk
 port trunk permit vlan 10 20 99
#
interface GigabitEthernet1/0/2
 port link-type access
 port access vlan 10
#
interface Vlan-interface99
 ip address 192.168.99.11 255.255.255.0
#
ip route-static 0.0.0.0 0 192.168.99.1
#''';

const String _h3cBasicRouter = '''interface GigabitEthernet1/0/1
 port link-type trunk
 port trunk permit vlan 10 20 99
#
interface Vlan-interface99
 ip address 192.168.99.11 255.255.255.0
#''';

const String _h3cVlan = '''vlan 10
 name Users
vlan 20
 name Servers
#
interface GigabitEthernet1/0/1
 port link-type trunk
 port trunk permit vlan 10 20 99
#
interface GigabitEthernet1/0/2
 port link-type access
 port access vlan 10
#''';

const String _h3cOspf = '''ospf 1 router-id 1.1.1.1
 area 0.0.0.0
  network 192.168.1.0 0.0.0.255
  network 203.0.113.0 0.0.0.3
 #
 silent-interface GigabitEthernet1/0/2
#''';

const String _h3cBgp = '''bgp 65001
 router-id 1.1.1.1
 peer 203.0.113.1 as-number 65000
 address-family ipv4 unicast
  network 192.168.1.0 255.255.255.0
  peer 203.0.113.1 enable
#''';

const String _h3cAcl = '''acl advanced 3000
 rule 5 permit tcp source 192.168.99.0 0.0.0.255 destination-port eq 22
 rule 10 deny ip
#
interface GigabitEthernet1/0/1
 packet-filter 3000 inbound
#''';

const String _h3cNat = '''acl basic 2000
 rule 5 permit source 192.168.1.0 0.0.0.255
#
interface GigabitEthernet1/0/1
 nat outbound 2000
#
interface GigabitEthernet1/0/2
 nat server protocol tcp global current-interface 8080 inside 192.168.1.100 80
#''';

String _block(String vendor, String type, bool sw) {
  switch (vendor) {
    case 'cisco':
      switch (type) {
        case 'vlan':
          return sw ? _ciscoVlanSwitch : _ciscoVlanRouter;
        case 'ospf':
          return _ciscoOspf;
        case 'bgp':
          return _ciscoBgp;
        case 'acl':
          return _ciscoAcl;
        case 'nat':
          return _ciscoNat;
        default:
          return sw ? _ciscoBasicSwitch : _ciscoBasicRouter;
      }
    case 'huawei':
      switch (type) {
        case 'vlan':
          return sw ? _huaweiVlanSwitch : _huaweiVlanRouter;
        case 'ospf':
          return _huaweiOspf;
        case 'bgp':
          return _huaweiBgp;
        case 'acl':
          return _huaweiAcl;
        case 'nat':
          return _huaweiNat;
        default:
          return sw ? _huaweiBasicSwitch : _huaweiBasicRouter;
      }
    default:
      switch (type) {
        case 'vlan':
          return _h3cVlan;
        case 'ospf':
          return _h3cOspf;
        case 'bgp':
          return _h3cBgp;
        case 'acl':
          return _h3cAcl;
        case 'nat':
          return _h3cNat;
        default:
          return sw ? _h3cBasicSwitch : _h3cBasicRouter;
      }
  }
}

/// 生成配置文本。
String generateConfig(String device, String type, String hostname) {
  final name = sanitizeHostname(hostname, device);
  final vendor = configVendorOf(device);
  final sw = isConfigSwitch(device);
  final head = vendor == 'cisco' ? 'hostname $name\n!' : 'sysname $name\n#';
  return '$head\n${_block(vendor, type, sw)}\n';
}
