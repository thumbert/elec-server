DateTime? asOf = DateTime.now();
String asOfSort = 'DESC';

DateTime? plannedStart;
String plannedStartSort = 'ASC';

DateTime? actualStart;

const pageSize = 15;

const columns = <String>[
  'as_of',
  'application_number',
  'company1',
  'station',
  'equipment_type',
  'equipment_description',
  'voltage',
  'planned_start',
  'planned_end',
  'actual_start',
  'actual_end',
  'status',
  'request_type',
  'is_economic',
  'is_overrun',
];
