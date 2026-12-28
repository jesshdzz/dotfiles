import assert from "node:assert"
import { calc } from "./calc.mjs"
const cases = { "2+2": "4", "0.1+0.2": "0.3", "1,500 x 2": "3000", "200+10%": "220", "80*25%": "20", "2^10": "1024", "(3+4)*2": "14", "1.05*2": "2.1", "010+1": "11", "-5+3": "-2",
    "2+": "", "7": "", "-7": "", "1/0": "", "firefox": "", "2024-12-28": "1984", "": "", "alert(1)": "", "3..2+1": "" }
for (const [text, wanted] of Object.entries(cases)) assert.strictEqual(calc(text), wanted, text)
console.log("Todo bien")
