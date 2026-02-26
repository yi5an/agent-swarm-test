const { add, subtract, multiply, divide, power } = require('../src/calculator');

describe('Calculator', () => {
  describe('add', () => {
    test('should add two positive numbers', () => {
      expect(add(2, 3)).toBe(5);
    });

    test('should add negative numbers', () => {
      expect(add(-2, -3)).toBe(-5);
    });

    test('should add positive and negative numbers', () => {
      expect(add(5, -3)).toBe(2);
    });
  });

  describe('subtract', () => {
    test('should subtract two positive numbers', () => {
      expect(subtract(5, 3)).toBe(2);
    });

    test('should subtract negative numbers', () => {
      expect(subtract(-5, -3)).toBe(-2);
    });
  });

  describe('multiply', () => {
    test('should multiply two positive numbers', () => {
      expect(multiply(2, 3)).toBe(6);
    });

    test('should multiply by zero', () => {
      expect(multiply(5, 0)).toBe(0);
    });

    test('should multiply negative numbers', () => {
      expect(multiply(-2, -3)).toBe(6);
    });
  });

  describe('divide', () => {
    test('should divide two positive numbers', () => {
      expect(divide(6, 3)).toBe(2);
    });

    test('should divide negative numbers', () => {
      expect(divide(-6, -3)).toBe(2);
    });

    test('should throw error when dividing by zero', () => {
      expect(() => divide(5, 0)).toThrow('Division by zero');
    });
  });

  describe('power', () => {
    test('should calculate square', () => {
      expect(power(2, 2)).toBe(4);
    });

    test('should calculate cube', () => {
      expect(power(2, 3)).toBe(8);
    });

    test('should handle negative exponent', () => {
      expect(power(2, -2)).toBe(0.25);
    });

    test('should handle exponent of zero', () => {
      expect(power(5, 0)).toBe(1);
    });

    test('should handle zero base', () => {
      expect(power(0, 5)).toBe(0);
    });

    test('should handle decimal base', () => {
      expect(power(2.5, 2)).toBeCloseTo(6.25);
    });
  });
});
