/// 公共 DNS 服务器（名称是文案键）。
const List<({String id, String primary, String secondary})> kPublicDns =
    <({String id, String primary, String secondary})>[
      (id: 'aliDns', primary: '223.5.5.5', secondary: '223.6.6.6'),
      (id: 'tencentDns', primary: '119.29.29.29', secondary: '182.254.116.116'),
      (id: 'baiduDns', primary: '180.76.76.76', secondary: ''),
      (id: 'dns114', primary: '114.114.114.114', secondary: '114.114.115.115'),
      (id: 'googleDns', primary: '8.8.8.8', secondary: '8.8.4.4'),
      (id: 'cloudflareDns', primary: '1.1.1.1', secondary: '1.0.0.1'),
      (id: 'quad9', primary: '9.9.9.9', secondary: '149.112.112.112'),
      (id: 'openDns', primary: '208.67.222.222', secondary: '208.67.220.220'),
    ];

/// 国内运营商 DNS：分组 id 是文案键，城市名直接展示。
const List<
  ({String id, List<({String city, String primary, String secondary})> servers})
>
kCarrierDns =
    <
      ({
        String id,
        List<({String city, String primary, String secondary})> servers,
      })
    >[
      (
        id: 'telecom',
        servers: [
          (city: '北京', primary: '219.141.136.10', secondary: '219.141.140.10'),
          (city: '上海', primary: '202.96.199.132', secondary: '202.96.209.5'),
          (city: '广东', primary: '202.96.128.86', secondary: '202.96.134.133'),
          (city: '江苏', primary: '218.2.135.1', secondary: '61.147.37.1'),
          (city: '浙江', primary: '202.101.172.35', secondary: '202.101.172.47'),
          (city: '湖北', primary: '202.103.24.68', secondary: '202.103.44.150'),
          (city: '四川', primary: '61.139.2.69', secondary: '218.6.248.1'),
          (city: '山东', primary: '219.146.1.66', secondary: '219.147.1.66'),
        ],
      ),
      (
        id: 'unicom',
        servers: [
          (
            city: '北京',
            primary: '123.123.123.123',
            secondary: '123.123.123.124',
          ),
          (city: '上海', primary: '210.22.70.3', secondary: '210.22.97.1'),
          (city: '广东', primary: '210.21.196.6', secondary: '221.5.88.88'),
          (city: '江苏', primary: '221.6.4.66', secondary: '221.6.4.67'),
          (city: '浙江', primary: '221.12.1.227', secondary: '221.12.33.227'),
          (
            city: '湖北',
            primary: '218.104.111.114',
            secondary: '218.104.111.122',
          ),
          (city: '山东', primary: '202.102.128.68', secondary: '202.102.134.68'),
        ],
      ),
      (
        id: 'mobile',
        servers: [
          (city: '北京', primary: '211.136.17.107', secondary: '211.136.20.203'),
          (city: '上海', primary: '211.136.112.50', secondary: '211.136.112.51'),
          (city: '广东', primary: '211.139.163.6', secondary: '211.139.163.7'),
          (city: '江苏', primary: '211.138.180.2', secondary: '211.138.180.3'),
          (city: '浙江', primary: '211.140.13.188', secondary: '211.140.13.189'),
        ],
      ),
    ];

/// 一行「主 / 备」的展示文本。
String dnsPairText(String primary, String secondary) =>
    secondary.isEmpty ? primary : '$primary  /  $secondary';
