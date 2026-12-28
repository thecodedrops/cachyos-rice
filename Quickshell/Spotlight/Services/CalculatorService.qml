pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    function evaluate(rawExpression) {
        if (typeof rawExpression !== "string") {
            return "";
        }

        const expr = rawExpression.trim();
        if (expr.length === 0) {
            return "";
        }

        try {
            const parser = new _Parser(expr);
            const value = parser.parseExpression();
            parser.expectEnd();

            if (typeof value !== "number" || !Number.isFinite(value)) {
                return "";
            }

            return _formatResult(value);
        } catch (e) {
            return "";
        }
    }

    function _formatResult(value) {
        const rounded = Math.abs(value) < 1e-12 ? 0 : Number(value.toPrecision(12));
        return Number.isFinite(rounded) ? String(rounded) : "";
    }

    // Recursive-descent math parser: supports +, -, *, /, %, ^, (), unary +/-,
    // pi/e constants, and basic Math functions without arbitrary code execution.
    readonly property var _Parser: (function() {
        const FUNCTIONS = {
            "abs": Math.abs,
            "sqrt": Math.sqrt,
            "cbrt": Math.cbrt,
            "sin": Math.sin,
            "cos": Math.cos,
            "tan": Math.tan,
            "asin": Math.asin,
            "acos": Math.acos,
            "atan": Math.atan,
            "log": Math.log10,
            "log10": Math.log10,
            "ln": Math.log,
            "exp": Math.exp,
            "floor": Math.floor,
            "ceil": Math.ceil,
            "round": Math.round
        };

        const CONSTANTS = {
            "pi": Math.PI,
            "e": Math.E
        };

        function Parser(input) {
            this.input = input;
            this.pos = 0;
        }

        Parser.prototype.skipWhitespace = function() {
            while (this.pos < this.input.length && /\s/.test(this.input[this.pos])) {
                this.pos++;
            }
        };

        Parser.prototype.expectEnd = function() {
            this.skipWhitespace();
            if (this.pos < this.input.length) {
                throw new Error("Unexpected trailing input");
            }
        };

        Parser.prototype.parseExpression = function() {
            let value = this.parseTerm();
            while (true) {
                this.skipWhitespace();
                const ch = this.input[this.pos];
                if (ch === "+") {
                    this.pos++;
                    value += this.parseTerm();
                } else if (ch === "-") {
                    this.pos++;
                    value -= this.parseTerm();
                } else {
                    break;
                }
            }
            return value;
        };

        Parser.prototype.parseTerm = function() {
            let value = this.parsePower();
            while (true) {
                this.skipWhitespace();
                const ch = this.input[this.pos];
                if (ch === "*") {
                    this.pos++;
                    value *= this.parsePower();
                } else if (ch === "/") {
                    this.pos++;
                    const divisor = this.parsePower();
                    if (divisor === 0) {
                        throw new Error("Division by zero");
                    }
                    value /= divisor;
                } else if (ch === "%") {
                    this.pos++;
                    const divisor = this.parsePower();
                    if (divisor === 0) {
                        throw new Error("Modulo by zero");
                    }
                    value %= divisor;
                } else {
                    break;
                }
            }
            return value;
        };

        Parser.prototype.parsePower = function() {
            const base = this.parseUnary();
            this.skipWhitespace();
            if (this.input[this.pos] === "^") {
                this.pos++;
                return Math.pow(base, this.parsePower());
            }
            return base;
        };

        Parser.prototype.parseUnary = function() {
            this.skipWhitespace();
            const ch = this.input[this.pos];
            if (ch === "+") {
                this.pos++;
                return this.parseUnary();
            }
            if (ch === "-") {
                this.pos++;
                return -this.parseUnary();
            }
            return this.parsePrimary();
        };

        Parser.prototype.parsePrimary = function() {
            this.skipWhitespace();
            const ch = this.input[this.pos];

            if (ch === "(") {
                this.pos++;
                const value = this.parseExpression();
                this.skipWhitespace();
                if (this.input[this.pos] !== ")") {
                    throw new Error("Missing closing parenthesis");
                }
                this.pos++;
                return value;
            }

            if (/[0-9.]/.test(ch)) {
                const start = this.pos;
                while (this.pos < this.input.length && /[0-9._]/.test(this.input[this.pos])) {
                    this.pos++;
                }
                if (this.pos < this.input.length && /[eE]/.test(this.input[this.pos])) {
                    this.pos++;
                    if (this.pos < this.input.length && /[+-]/.test(this.input[this.pos])) {
                        this.pos++;
                    }
                    while (this.pos < this.input.length && /[0-9]/.test(this.input[this.pos])) {
                        this.pos++;
                    }
                }
                const numStr = this.input.slice(start, this.pos).replace(/_/g, "");
                const num = Number(numStr);
                if (!Number.isFinite(num) || numStr === "." || numStr === "") {
                    throw new Error("Invalid number");
                }
                return num;
            }

            if (/[a-zA-Z_]/.test(ch)) {
                const start = this.pos;
                while (this.pos < this.input.length && /[a-zA-Z0-9_]/.test(this.input[this.pos])) {
                    this.pos++;
                }
                const ident = this.input.slice(start, this.pos).toLowerCase();

                this.skipWhitespace();
                if (this.input[this.pos] === "(") {
                    const fn = FUNCTIONS[ident];
                    if (!fn) {
                        throw new Error("Unknown function");
                    }
                    this.pos++;
                    const arg = this.parseExpression();
                    this.skipWhitespace();
                    if (this.input[this.pos] !== ")") {
                        throw new Error("Missing closing parenthesis");
                    }
                    this.pos++;
                    return fn(arg);
                }

                if (Object.prototype.hasOwnProperty.call(CONSTANTS, ident)) {
                    return CONSTANTS[ident];
                }

                throw new Error("Unknown identifier");
            }

            throw new Error("Unexpected token");
        };

        return Parser;
    })()
}