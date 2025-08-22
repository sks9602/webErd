package com.myframework.util;

import java.io.FileInputStream;
import java.io.IOException;

import org.apache.poi.hssf.usermodel.HSSFCell;
import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.ss.util.RegionUtil;
import org.apache.poi.xssf.usermodel.XSSFCell;
import org.apache.poi.xssf.usermodel.XSSFRow;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import lombok.extern.slf4j.Slf4j;

@Slf4j
public class ExcelUtil {

	public static Cell createCell(Row row, int idx) {
		
		Cell cell = row.createCell(idx);
		
		return cell;
	}
	
	public static Cell createCell(Row row, String _col) {
		int idx = 0;
		int len = _col.length();
		String col = _col.toUpperCase();
		
		for(int i=0; i<len;i++) {
			idx += col.charAt(i) -'A';
			idx += i;
		}
		Cell cell = row.createCell(idx);
		
		return cell;
	}
	
	public static int getColumn(String _col) {
		int idx = 0;
		int len = _col.length();
		String col = _col.toUpperCase();
		
		for(int i=0; i<len;i++) {
			idx += col.charAt(i) -'A';
			idx += i;
		}
		
		return idx;
	}
	
	public static void mergeCell(Sheet sheet, int sRow, int eRow, String _sCol, String _eCol) {
		CellRangeAddress cellRangeAddress = new CellRangeAddress(sRow, eRow, getColumn(_sCol), getColumn(_eCol));
		sheet.addMergedRegion(cellRangeAddress);
	}
	
	public static void mergeCell(Sheet sheet, int sRow, int eRow, String _sCol, String _eCol, boolean border) {
		CellRangeAddress cellRangeAddress = new CellRangeAddress(sRow, eRow, getColumn(_sCol), getColumn(_eCol));
		sheet.addMergedRegion(cellRangeAddress);

		RegionUtil.setBorderTop(BorderStyle.THIN, cellRangeAddress, sheet);
		RegionUtil.setBorderLeft(BorderStyle.THIN, cellRangeAddress, sheet);
		RegionUtil.setBorderRight(BorderStyle.THIN, cellRangeAddress, sheet);
		RegionUtil.setBorderBottom(BorderStyle.THIN, cellRangeAddress, sheet);
	}
	
	
	public static Workbook getWorkBook(String file) {
		FileInputStream fileInputStream;
		Workbook workbook = null;
		try {
			fileInputStream = new FileInputStream(file);

			if (file.endsWith("xlsx")) {
			    workbook = new XSSFWorkbook(fileInputStream);
			} else if (file.endsWith("xls")) {
			    workbook = new HSSFWorkbook(fileInputStream);
			}
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
			

		return workbook;
	}
	
	/*
	public static Workbook getWorkBook(String filePath) throws IOException {
	    try (FileInputStream fis = new FileInputStream(filePath)) {
	        byte[] header = new byte[8];
	        int bytesRead = fis.read(header);
	        
	        if (bytesRead >= 8) {
	            // .xls (OLE2 Compound Document)
	            if (header[0] == (byte) 0xD0 && header[1] == (byte) 0xCF &&
	                header[2] == (byte) 0x11 && header[3] == (byte) 0xE0) {
	                return new HSSFWorkbook(fis);
	            }
	            // .xlsx/.xlsm (ZIP)
	            else if (header[0] == (byte) 0x50 && header[1] == (byte) 0x4B) {
	                return new XSSFWorkbook(fis);
	            }
	        }
	        return null;
	    }
	}
	*/
	public static Sheet getSheet(Workbook workbook, int sheetAt) {
		return workbook.getSheetAt(sheetAt);
	}
	
	
	public static Row getRow(Sheet sheet, int rowindex) {
		return sheet.getRow(rowindex);
	}
	
	public static Cell getCell(Row row, short columnIndex) {
		return row.getCell(columnIndex);
	}
	
	public static String getCellValue(Sheet sheet, int rowIndex, String col) {
		
		Row row = sheet.getRow(rowIndex);
		
		int columnIndex =  getColumn(col);
		Cell cell=row.getCell(columnIndex);

        String value="";
        //셀이 빈값일경우를 위한 널체크
        if(cell==null){
        	value="";
        }else{
            //타입별로 내용 읽기
            if(cell.getCellType() == CellType.NUMERIC ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.STRING ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.BLANK ) {
            	value = "";
            } else if(cell.getCellType() == CellType.BOOLEAN ) {
            	value = String.valueOf(cell.getBooleanCellValue());
            } else if(cell.getCellType() == CellType.ERROR ) {
            	value = "";
            }
        }
        return value;
	}

	public static String getCellValue(Sheet sheet, int rowIndex, int columnIndex) {
		
		Row row = sheet.getRow(rowIndex);
		
		Cell cell=row.getCell(columnIndex);

		log.info(" cell {}", cell);
        String value="";
        //셀이 빈값일경우를 위한 널체크
        if(cell==null){
        	value="";
        }else{
    		log.info("CellType {}", cell.getCellType());

    		//타입별로 내용 읽기
            if(cell.getCellType() == CellType.NUMERIC ) {
            	value = String.valueOf(cell.getNumericCellValue());
            } else if(cell.getCellType() == CellType.STRING ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.BLANK ) {
            	value = "";
            } else if(cell.getCellType() == CellType.BOOLEAN ) {
            	value = String.valueOf(cell.getBooleanCellValue());
            } else if(cell.getCellType() == CellType.ERROR ) {
            	value = "";
            }
            

    		log.info("value {}", value);
        }
        return value;
	}
	
	public static String getCellValue(HSSFSheet sheet, int rowIndex, String col) {
		
		HSSFRow row = sheet.getRow(rowIndex);
		
		int columnIndex =  getColumn(col);
		HSSFCell cell=row.getCell(columnIndex);

        String value="";
        //셀이 빈값일경우를 위한 널체크
        if(cell==null){
        	value="";
        }else{
            //타입별로 내용 읽기
            if(cell.getCellType() == CellType.NUMERIC ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.STRING ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.BLANK ) {
            	value = "";
            } else if(cell.getCellType() == CellType.BOOLEAN ) {
            	value = String.valueOf(cell.getBooleanCellValue());
            } else if(cell.getCellType() == CellType.ERROR ) {
            	value = "";
            }
        }
        return value;
	}
	
	public static String getCellValue(XSSFSheet sheet, int rowIndex, String col) {
		
		XSSFRow row = sheet.getRow(rowIndex);
		
		int columnIndex =  getColumn(col);
		XSSFCell cell=row.getCell(columnIndex);

        String value="";
        //셀이 빈값일경우를 위한 널체크
        if(cell==null){
        	value="";
        }else{
            //타입별로 내용 읽기
            if(cell.getCellType() == CellType.NUMERIC ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.STRING ) {
            	value = cell.getStringCellValue();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.FORMULA ) {
            	value = cell.getCellFormula();
            } else if(cell.getCellType() == CellType.BLANK ) {
            	value = "";
            } else if(cell.getCellType() == CellType.BOOLEAN ) {
            	value = String.valueOf(cell.getBooleanCellValue());
            } else if(cell.getCellType() == CellType.ERROR ) {
            	value = "";
            }
        }
        
        return value;
	}
}
