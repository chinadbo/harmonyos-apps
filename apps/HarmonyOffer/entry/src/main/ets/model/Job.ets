import { JobStage, Priority } from './Enums';

export class Job {
  id: number;
  company: string;
  title: string;
  city: string;
  salaryMin: number;
  salaryMax: number;
  monthsPerYear: number;
  source: string;
  stage: JobStage;
  priority: Priority;
  appliedDate: string;
  note: string;

  constructor(
    id: number = 0,
    company: string = '',
    title: string = '',
    city: string = '',
    salaryMin: number = 0,
    salaryMax: number = 0,
    monthsPerYear: number = 13,
    source: string = '官网',
    stage: JobStage = JobStage.WISHLIST,
    priority: Priority = Priority.MID,
    appliedDate: string = '',
    note: string = ''
  ) {
    this.id = id;
    this.company = company;
    this.title = title;
    this.city = city;
    this.salaryMin = salaryMin;
    this.salaryMax = salaryMax;
    this.monthsPerYear = monthsPerYear;
    this.source = source;
    this.stage = stage;
    this.priority = priority;
    this.appliedDate = appliedDate;
    this.note = note;
  }
}
