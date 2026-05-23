enum DebtType {
  creditCard('บัตรเครดิต'),
  loan('สินเชื่อ'),
  utility('สาธารณูปโภค'),
  internet('อินเทอร์เน็ต'),
  housing('บ้าน'),
  cashCard('บัตรกดเงินสด'),
  other('อื่นๆ');

  const DebtType(this.label);

  final String label;
}

enum DueRule {
  onDay('วันครบกำหนด'),
  beforeDay('ชำระก่อนวันที่');

  const DueRule(this.label);

  final String label;
}
