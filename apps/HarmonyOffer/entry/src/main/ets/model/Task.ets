export class Task {
  id: number;
  jobId: number;
  title: string;
  dueDate: string;
  done: boolean;
  note: string;

  constructor(
    id: number = 0,
    jobId: number = 0,
    title: string = '',
    dueDate: string = '',
    done: boolean = false,
    note: string = ''
  ) {
    this.id = id;
    this.jobId = jobId;
    this.title = title;
    this.dueDate = dueDate;
    this.done = done;
    this.note = note;
  }
}
