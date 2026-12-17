export class Resume {
  id: number;
  version: string;
  title: string;
  updatedDate: string;
  summary: string;
  usedCount: number;

  constructor(
    id: number = 0,
    version: string = '',
    title: string = '',
    updatedDate: string = '',
    summary: string = '',
    usedCount: number = 0
  ) {
    this.id = id;
    this.version = version;
    this.title = title;
    this.updatedDate = updatedDate;
    this.summary = summary;
    this.usedCount = usedCount;
  }
}
