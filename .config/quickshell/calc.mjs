// Calculadora del buscador. Devuelve "" si el texto no es una cuenta. Prueba: node calc.test.mjs
export function calc(text) {
    let sum = text.replace(/[\s,]/g, "").replace(/[x×]/g, "*").replace(/÷/g, "/")     // la coma separa miles
    if (!/^[\d.+\-*/()^%]+$/.test(sum) || !/\d[)%]*[-+*/^%]/.test(sum)) return ""       // solo números y operadores: por eso es seguro evaluarlo
    sum = sum.replace(/^([\d.]+)([+-])([\d.]+)%$/, "$1*(1$2$3/100)")                   // 200+10% son 220
        .replace(/([\d.]+)%/g, "($1/100)").replace(/\^/g, "**").replace(/(^|[^\d.])0+(?=\d)/g, "$1")
    try {
        const result = Function("return " + sum)()
        return Number.isFinite(result) ? String(Number(result.toPrecision(12))) : ""
    } catch (error) { return "" }
}
