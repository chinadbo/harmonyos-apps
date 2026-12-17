import { JobStage } from './Enums';

export class StageLog {
  id: number;
  jobId: number;
  fromStage: JobStage;
  toStage: JobStage;
  date: string;
  note: string;

  constructor(
    id: number = 0,
    jobId: number = 0,
    fromStage: JobStage = JobStage.WISHLIST,
    toStage: JobStage = JobStage.WISHLIST,
    date: string = '',
    note: string = ''
  ) {
    this.id = id;
    this.jobId = jobId;
    this.fromStage = fromStage;
    this.toStage = toStage;
    this.date = date;
    this.note = note;
  }
}
