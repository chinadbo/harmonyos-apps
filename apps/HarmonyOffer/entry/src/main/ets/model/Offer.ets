import { OfferStatus } from './Enums';

export class Offer {
  id: number;
  jobId: number;
  salaryMonth: number;
  monthsPerYear: number;
  bonus: number;
  stockPerYear: number;
  city: string;
  cityFactor: number;
  scoreGrowth: number;
  scoreStable: number;
  deadline: string;
  status: OfferStatus;
  note: string;

  constructor(
    id: number = 0,
    jobId: number = 0,
    salaryMonth: number = 0,
    monthsPerYear: number = 13,
    bonus: number = 0,
    stockPerYear: number = 0,
    city: string = '',
    cityFactor: number = 1,
    scoreGrowth: number = 5,
    scoreStable: number = 5,
    deadline: string = '',
    status: OfferStatus = OfferStatus.PENDING,
    note: string = ''
  ) {
    this.id = id;
    this.jobId = jobId;
    this.salaryMonth = salaryMonth;
    this.monthsPerYear = monthsPerYear;
    this.bonus = bonus;
    this.stockPerYear = stockPerYear;
    this.city = city;
    this.cityFactor = cityFactor;
    this.scoreGrowth = scoreGrowth;
    this.scoreStable = scoreStable;
    this.deadline = deadline;
    this.status = status;
    this.note = note;
  }
}
