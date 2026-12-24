export const YARN_MATERIALS: string[] = ["羊毛", "棉", "腈纶", "混纺", "马海毛", "真丝", "其他"];

export class Yarn {
  id: number = 0;
  brand: string = "";
  colorCode: string = "";
  colorName: string = "";
  material: string = "羊毛";
  weightG: number = 0;
  lengthM: number = 0;
  remainingG: number = 0;
  needleSuggest: string = "";
  price: number = 0;
  purchaseDate: string = "";
  swatchColor: string = "#8A6D3B";
  note: string = "";
  createdAt: number = 0;

  constructor(
    id: number = 0,
    brand: string = "",
    colorCode: string = "",
    colorName: string = "",
    material: string = "羊毛",
    weightG: number = 0,
    lengthM: number = 0,
    remainingG: number = 0,
    needleSuggest: string = "",
    price: number = 0,
    purchaseDate: string = "",
    swatchColor: string = "#8A6D3B",
    note: string = "",
    createdAt: number = 0
  ) {
    this.id = id;
    this.brand = brand;
    this.colorCode = colorCode;
    this.colorName = colorName;
    this.material = material;
    this.weightG = weightG;
    this.lengthM = lengthM;
    this.remainingG = remainingG;
    this.needleSuggest = needleSuggest;
    this.price = price;
    this.purchaseDate = purchaseDate;
    this.swatchColor = swatchColor;
    this.note = note;
    this.createdAt = createdAt;
  }
}
