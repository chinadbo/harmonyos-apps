export class KinResult {
  myToThem: string = '';
  themToMe: string = '';
  pathDesc: string = '';
  degree: number = 0;
  ok: boolean = false;

  constructor(
    myToThem: string = '',
    themToMe: string = '',
    pathDesc: string = '',
    degree: number = 0,
    ok: boolean = false
  ) {
    this.myToThem = myToThem;
    this.themToMe = themToMe;
    this.pathDesc = pathDesc;
    this.degree = degree;
    this.ok = ok;
  }
}
