class BankOption {
  const BankOption(this.code, this.name);

  final String code;
  final String name;
}

const List<BankOption> supportedBanks = [
  BankOption('BCA', 'Bank Central Asia (BCA)'),
  BankOption('MANDIRI', 'Bank Mandiri'),
  BankOption('BNI', 'Bank Negara Indonesia (BNI)'),
  BankOption('BRI', 'Bank Rakyat Indonesia (BRI)'),
  BankOption('BSI', 'Bank Syariah Indonesia (BSI)'),
  BankOption('CIMB', 'CIMB Niaga'),
  BankOption('PERMATA', 'Bank Permata'),
  BankOption('DANAMON', 'Bank Danamon'),
  BankOption('BTN', 'Bank Tabungan Negara (BTN)'),
  BankOption('MAYBANK', 'Maybank Indonesia'),
  BankOption('PANIN', 'Panin Bank'),
  BankOption('OCBC', 'OCBC NISP'),
  BankOption('BTPN', 'Bank BTPN / Jenius'),
  BankOption('BPD_BALI', 'Bank BPD Bali'),
  BankOption('SEABANK', 'SeaBank Indonesia'),
  BankOption('JAGO', 'Bank Jago'),
];

BankOption? bankByCode(String? code) {
  if (code == null) return null;
  for (final b in supportedBanks) {
    if (b.code == code) return b;
  }
  return null;
}
