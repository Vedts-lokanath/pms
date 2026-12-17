package com.vts.pfms.print.service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.CellValue;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.FormulaEvaluator;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.ss.util.CellReference;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import com.vts.pfms.print.model.ProjectExpenditureHead;

/** Creates the Excel template and checks an uploaded file against it. */
public final class ExpenditureHeadExcel {

	/** Fixed heads of expenditure. The first 10 belong to minor head 052, the last one to 111. */
	public static final String[] HEADS = {
		"Transportation (Movement of Stores)",
		"Equipment/Stores",
		"CARS/CAPSI",
		"Consultancy Contracts",
		"Job Work/Contracts/ Technical Services/Work Package",
		"Hiring of Transport",
		"FOL for Project Vehicles",
		"Contingency & Miscellaneous",
		"Plant & Machinery",
		"Project related Vehicles",
		"Works"
	};

	public static final String MINOR_HEAD_052 = "052\n(Code Head – 929/25)*";
	public static final String MINOR_HEAD_111 = "111";

	private static final String MAJOR_HEAD = "Major Head 4076 – Capital\nSub Major Head – 05";
	private static final String UNIT = "(₹ in Cr)";
	private static final String[] AMOUNT_COLUMNS = {
		"Sanctioned (RE)", "Sanctioned (FE)",
		"Expenditure (RE)", "Expenditure (FE)",
		"Commitment (RE)", "Commitment (FE)",
		"In-Pipeline (RE)", "In-Pipeline (FE)",
		"Balance (RE)", "Balance (FE)"
	};
	private static final BigDecimal MAX_AMOUNT = new BigDecimal("9999999999999.99");

	// zero based positions in the sheet
	private static final int FIRST_DATA_ROW = 3;
	private static final int TOTAL_ROW = FIRST_DATA_ROW + HEADS.length;
	private static final int WORKS_ROW = TOTAL_ROW - 1;
	private static final int FIRST_AMOUNT_COL = 2;
	private static final int LAST_COL = FIRST_AMOUNT_COL + AMOUNT_COLUMNS.length - 1;

	private ExpenditureHeadExcel() { }

	public static class Result {
		public final List<ProjectExpenditureHead> rows = new ArrayList<>();
		public final List<String> errors = new ArrayList<>();
	}

	public static String minorHeadOf(int index) {
		return index < HEADS.length - 1 ? MINOR_HEAD_052 : MINOR_HEAD_111;
	}

	/* ------------------------------------------------ template ------------------------------------------------ */

	public static byte[] createTemplate() throws IOException {
		try (Workbook book = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
			Sheet sheet = book.createSheet("Expenditure");

			Font bold = book.createFont();
			bold.setBold(true);
			CellStyle header = style(book, HorizontalAlignment.CENTER);
			header.setFont(bold);
			CellStyle text = style(book, HorizontalAlignment.LEFT);
			CellStyle amount = style(book, HorizontalAlignment.RIGHT);
			amount.setDataFormat(book.createDataFormat().getFormat("0.00"));

			for (int r = 0; r <= TOTAL_ROW; r++) {
				Row row = sheet.createRow(r);
				for (int c = 0; c <= LAST_COL; c++) {
					row.createCell(c).setCellStyle(r < FIRST_DATA_ROW || r == TOTAL_ROW ? header : c < FIRST_AMOUNT_COL ? text : amount);
				}
			}

			set(sheet, 0, 0, "Minor Head");
			set(sheet, 0, 1, MAJOR_HEAD);
			set(sheet, 1, FIRST_AMOUNT_COL, UNIT);
			set(sheet, 2, 1, "Heads of Expenditure");
			for (int i = 0; i < AMOUNT_COLUMNS.length; i++) {
				set(sheet, 0, FIRST_AMOUNT_COL + i, AMOUNT_COLUMNS[i]);
				set(sheet, 2, FIRST_AMOUNT_COL + i, i % 2 == 0 ? "RE" : "FE");
			}
			set(sheet, FIRST_DATA_ROW, 0, MINOR_HEAD_052);
			set(sheet, WORKS_ROW, 0, MINOR_HEAD_111);
			set(sheet, TOTAL_ROW, 0, "TOTAL");

			for (int i = 0; i < HEADS.length; i++) {
				int r = FIRST_DATA_ROW + i;
				int n = r + 1;
				set(sheet, r, 1, HEADS[i]);
				// RE balance = C-E-G-I (K); FE balance = D-F-H-J (L)
				sheet.getRow(r).getCell(FIRST_AMOUNT_COL + 8).setCellFormula("C" + n + "-E" + n + "-G" + n + "-I" + n);
				sheet.getRow(r).getCell(FIRST_AMOUNT_COL + 9).setCellFormula("D" + n + "-F" + n + "-H" + n + "-J" + n);
			}
			for (int c = FIRST_AMOUNT_COL; c <= LAST_COL; c++) {
				String col = CellReference.convertNumToColString(c);
				Cell total = sheet.getRow(TOTAL_ROW).getCell(c);
				total.setCellStyle(amount);
				total.setCellFormula("SUM(" + col + (FIRST_DATA_ROW + 1) + ":" + col + TOTAL_ROW + ")");
			}

			sheet.addMergedRegion(new CellRangeAddress(0, 2, 0, 0));
			sheet.addMergedRegion(new CellRangeAddress(0, 1, 1, 1));
			sheet.addMergedRegion(new CellRangeAddress(1, 1, FIRST_AMOUNT_COL, LAST_COL));
			sheet.addMergedRegion(new CellRangeAddress(FIRST_DATA_ROW, WORKS_ROW - 1, 0, 0));
			sheet.addMergedRegion(new CellRangeAddress(TOTAL_ROW, TOTAL_ROW, 0, 1));

			sheet.setColumnWidth(0, 18 * 256);
			sheet.setColumnWidth(1, 52 * 256);
			for (int c = FIRST_AMOUNT_COL; c <= LAST_COL; c++) {
				sheet.setColumnWidth(c, 16 * 256);
			}
			sheet.getRow(0).setHeightInPoints(34);
			sheet.getPrintSetup().setLandscape(true);
			sheet.setFitToPage(true);
			sheet.setForceFormulaRecalculation(true);

			book.write(out);
			return out.toByteArray();
		}
	}

	private static CellStyle style(Workbook book, HorizontalAlignment alignment) {
		CellStyle style = book.createCellStyle();
		style.setBorderTop(BorderStyle.THIN);
		style.setBorderBottom(BorderStyle.THIN);
		style.setBorderLeft(BorderStyle.THIN);
		style.setBorderRight(BorderStyle.THIN);
		style.setAlignment(alignment);
		style.setVerticalAlignment(VerticalAlignment.CENTER);
		style.setWrapText(true);
		return style;
	}

	private static void set(Sheet sheet, int r, int c, String value) {
		sheet.getRow(r).getCell(c).setCellValue(value);
	}

	/* ------------------------------------------------ upload check ------------------------------------------------ */

	public static Result parse(InputStream in) {
		Result result = new Result();
		try (Workbook book = new XSSFWorkbook(in)) {
			Sheet sheet = book.getSheetAt(0);
			FormulaEvaluator evaluator = book.getCreationHelper().createFormulaEvaluator();

			checkLayout(sheet, result.errors);
			if (result.errors.isEmpty()) {       // amounts are checked only when the layout is correct
				readAmounts(sheet, evaluator, result);
			}
		} catch (Exception e) {
			result.errors.add("The file could not be read. Please upload a valid .xlsx file made from the template.");
		}
		if (!result.errors.isEmpty()) {
			result.rows.clear();                 // nothing is accepted when there is any error
		}
		return result;
	}

	private static void checkLayout(Sheet sheet, List<String> errors) {
		expect(sheet, 0, 0, "Minor Head", errors);
		expect(sheet, 0, 1, MAJOR_HEAD, errors);
		expect(sheet, 1, FIRST_AMOUNT_COL, UNIT, errors);
		expect(sheet, 2, 1, "Heads of Expenditure", errors);
		for (int i = 0; i < AMOUNT_COLUMNS.length; i++) {
			expect(sheet, 0, FIRST_AMOUNT_COL + i, AMOUNT_COLUMNS[i], errors);
			expect(sheet, 2, FIRST_AMOUNT_COL + i, i % 2 == 0 ? "RE" : "FE", errors);
		}
		for (int i = 0; i < HEADS.length; i++) {
			expect(sheet, FIRST_DATA_ROW + i, 1, HEADS[i], errors);
		}

		// minor head : 052 (code head text may differ) for the first block, 111 for Works
		if (!read(sheet, FIRST_DATA_ROW, 0).startsWith("052")) {
			errors.add("Cell A" + (FIRST_DATA_ROW + 1) + ": Minor Head must start with 052");
		}
		for (int r = FIRST_DATA_ROW + 1; r < WORKS_ROW; r++) {
			if (!read(sheet, r, 0).isEmpty()) {
				errors.add("Cell A" + (r + 1) + ": must be empty (part of minor head 052)");
			}
		}
		expect(sheet, WORKS_ROW, 0, MINOR_HEAD_111, errors);
		expect(sheet, TOTAL_ROW, 0, "TOTAL", errors);

		// no additional rows or columns
		for (Row row : sheet) {
			for (Cell cell : row) {
				boolean outside = cell.getRowIndex() > TOTAL_ROW || cell.getColumnIndex() > LAST_COL;
				if (outside && cell.getCellType() != CellType.BLANK && !new DataFormatter().formatCellValue(cell).trim().isEmpty()) {
					errors.add("Cell " + cell.getAddress().formatAsString() + ": extra data is not allowed outside the template");
				}
			}
		}
	}

	private static void readAmounts(Sheet sheet, FormulaEvaluator evaluator, Result result) {
		BigDecimal[] sums = new BigDecimal[AMOUNT_COLUMNS.length];
		for (int i = 0; i < sums.length; i++) {
			sums[i] = BigDecimal.ZERO;
		}
		String minorHead052 = read(sheet, FIRST_DATA_ROW, 0, true);

		for (int i = 0; i < HEADS.length; i++) {
			int r = FIRST_DATA_ROW + i;
			BigDecimal[] v = new BigDecimal[AMOUNT_COLUMNS.length];
			boolean complete = true;
			for (int k = 0; k < v.length; k++) {
				boolean balanceAllowed = k >= 8;
				v[k] = amount(sheet, evaluator, r, FIRST_AMOUNT_COL + k, balanceAllowed, result.errors);
				if (v[k] == null) {
					complete = false;
				} else {
					sums[k] = sums[k].add(v[k]);
				}
			}
			if (!complete) {
				continue;
			}

			BigDecimal expectedRe = v[0].subtract(v[2]).subtract(v[4]).subtract(v[6]);
			if (v[8].compareTo(expectedRe) != 0) {
				result.errors.add("Cell " + address(r, FIRST_AMOUNT_COL + 8) + ": RE Balance must be "
						+ expectedRe.toPlainString() + " (RE Sanctioned - RE Expenditure - RE Commitment - RE In-Pipeline), found "
						+ v[8].toPlainString());
			}

			BigDecimal expectedFe = v[1].subtract(v[3]).subtract(v[5]).subtract(v[7]);
			if (v[9].compareTo(expectedFe) != 0) {
				result.errors.add("Cell " + address(r, FIRST_AMOUNT_COL + 9) + ": FE Balance must be "
						+ expectedFe.toPlainString() + " (FE Sanctioned - FE Expenditure - FE Commitment - FE In-Pipeline), found "
						+ v[9].toPlainString());
			}

			ProjectExpenditureHead row = new ProjectExpenditureHead();
			row.setMinorHead(i < HEADS.length - 1 ? minorHead052 : MINOR_HEAD_111);
			row.setHeadName(HEADS[i]);
			row.setRowOrder(i + 1);
			row.setSanctionedRe(v[0]);
			row.setSanctionedFe(v[1]);
			row.setExpenditureRe(v[2]);
			row.setExpenditureFe(v[3]);
			row.setCommitmentRe(v[4]);
			row.setCommitmentFe(v[5]);
			row.setInPipelineRe(v[6]);
			row.setInPipelineFe(v[7]);
			row.setBalanceRe(v[8]);
			row.setBalanceFe(v[9]);
			// keep legacy FE columns populated for backward compatibility with older queries
			row.setSanctioned(v[1]);
			row.setExpenditure(v[3]);
			row.setCommitment(v[5]);
			row.setInPipeline(v[7]);
			row.setBalance(v[9]);
			result.rows.add(row);
		}

		if (!result.errors.isEmpty()) {
			return;
		}
		for (int k = 0; k < sums.length; k++) {
			BigDecimal total = amount(sheet, evaluator, TOTAL_ROW, FIRST_AMOUNT_COL + k, true, result.errors);
			if (total != null && total.compareTo(sums[k]) != 0) {
				result.errors.add("Cell " + address(TOTAL_ROW, FIRST_AMOUNT_COL + k) + ": TOTAL of "
						+ AMOUNT_COLUMNS[k] + " must be " + sums[k].toPlainString() + ", found "
						+ total.toPlainString());
			}
		}
	}

	/** Returns the amount with 2 decimals, or null after adding the reason to errors. */
	private static BigDecimal amount(Sheet sheet, FormulaEvaluator evaluator, int r, int c, boolean negativeAllowed, List<String> errors) {
		String where = "Cell " + address(r, c) + ": ";
		Cell cell = sheet.getRow(r) != null ? sheet.getRow(r).getCell(c) : null;
		if (cell == null || cell.getCellType() == CellType.BLANK) {
			errors.add(where + "value is missing (enter 0 if there is no amount)");
			return null;
		}
		CellValue value;
		try {
			value = evaluator.evaluate(cell);
		} catch (Exception e) {
			errors.add(where + "the formula could not be calculated");
			return null;
		}
		if (value == null || value.getCellType() != CellType.NUMERIC) {
			errors.add(where + "must be a number");
			return null;
		}
		double number = value.getNumberValue();
		if (Double.isNaN(number) || Double.isInfinite(number)) {
			errors.add(where + "must be a number");
			return null;
		}
		BigDecimal rounded = BigDecimal.valueOf(number).setScale(2, RoundingMode.HALF_UP);
		if (Math.abs(rounded.doubleValue() - number) > 0.000001) {
			errors.add(where + "only 2 decimal places are allowed");
			return null;
		}
		if (!negativeAllowed && rounded.signum() < 0) {
			errors.add(where + "negative value is not allowed");
			return null;
		}
		if (rounded.abs().compareTo(MAX_AMOUNT) > 0) {
			errors.add(where + "value is too large");
			return null;
		}
		return rounded;
	}

	private static void expect(Sheet sheet, int r, int c, String expected, List<String> errors) {
		String found = read(sheet, r, c);
		if (!normalize(found).equals(normalize(expected))) {
			errors.add("Cell " + address(r, c) + ": expected \"" + expected.replace('\n', ' ') + "\", found \"" + found + "\"");
		}
	}

	private static String read(Sheet sheet, int r, int c) {
		return read(sheet, r, c, false);
	}

	private static String read(Sheet sheet, int r, int c, boolean keepLines) {
		Row row = sheet.getRow(r);
		Cell cell = row != null ? row.getCell(c) : null;
		String value = cell == null ? "" : new DataFormatter().formatCellValue(cell).trim();
		value = keepLines ? value.replace("\r", "") : value.replaceAll("\\s+", " ");
		return value.length() > 100 ? value.substring(0, 100) : value;
	}

	/** Compares only letters and digits, so spacing, line breaks and dash style do not matter. */
	private static String normalize(String s) {
		return s.toLowerCase().replaceAll("[^a-z0-9]", "");
	}

	private static String address(int r, int c) {
		return CellReference.convertNumToColString(c) + (r + 1);
	}
}