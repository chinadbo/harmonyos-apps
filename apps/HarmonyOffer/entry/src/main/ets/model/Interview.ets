import { InterviewMode, InterviewRound } from './Enums';

export class Interview {
  id: number;
  jobId: number;
  round: InterviewRound;
  date: string;
  time: string;
  mode: InterviewMode;
  interviewer: string;
  durationMin: number;
  rating: number;
  feedback: string;

  constructor(
    id: number = 0,
    jobId: number = 0,
    round: InterviewRound = InterviewRound.FIRST,
    date: string = '',
    time: string = '',
    mode: InterviewMode = InterviewMode.ONSITE,
    interviewer: string = '',
    durationMin: number = 60,
    rating: number = 0,
    feedback: string = ''
  ) {
    this.id = id;
    this.jobId = jobId;
    this.round = round;
    this.date = date;
    this.time = time;
    this.mode = mode;
    this.interviewer = interviewer;
    this.durationMin = durationMin;
    this.rating = rating;
    this.feedback = feedback;
  }
}
