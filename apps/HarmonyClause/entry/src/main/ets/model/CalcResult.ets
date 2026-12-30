export interface ServiceSpan {
  years: number;
  months: number;
  days: number;
  totalMonths: number;
  payMonths: number;
  text: string;
}

export interface SeveranceReq {
  start: string;
  end: string;
  monthlySalary: number;
  avgCityWage: number;
  leaveType: string;
}

export interface SeveranceResult {
  span: ServiceSpan;
  coefficient: number;
  baseSalary: number;
  capped: boolean;
  capYears: boolean;
  payMonths: number;
  amount: number;
  noticePay: number;
  total: number;
  taxFree: boolean;
  lines: string[];
  warnings: string[];
}

export interface OvertimeReq {
  monthlySalary: number;
  weekdayHours: number;
  restdayHours: number;
  holidayHours: number;
}

export interface OvertimeResult {
  dayWage: number;
  hourlyWage: number;
  weekdayPay: number;
  restdayPay: number;
  holidayPay: number;
  total: number;
  lines: string[];
}

export interface AnnualReq {
  workYears: number;
  daysWorkedThisYear: number;
  unusedDays: number;
  monthlySalary: number;
}

export interface AnnualResult {
  entitledDays: number;
  proratedDays: number;
  payableDays: number;
  dayWage: number;
  amount300: number;
  extra200: number;
  lines: string[];
  warnings: string[];
}
