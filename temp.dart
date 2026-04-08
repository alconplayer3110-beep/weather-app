void main() {
  Map<String, dynamic> json = {'timezone': 0};
  String? tz = json['timezone'];
  print('tz runtimeType=${tz.runtimeType} value=${tz}');
}
