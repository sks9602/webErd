package com.admin.erd.download.controller;

import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.util.ArrayList;

import org.apache.poi.hssf.util.HSSFColor;
import org.apache.poi.openxml4j.util.ZipSecureFile;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.admin.erd.download.service.DownLoadSvc;
import com.admin.pms.pms.controller.PmsSvc;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;
import com.myframework.util.ExcelUtil;
import com.myframework.util.MapHasList;
import com.myframework.was.param.RequestParamMap;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@RestController
@Slf4j
public class DownloadCtrl {

	@Resource(name = "downLoadSvc")
	private DownLoadSvc downLoadSvc;
	
	@Resource(name = "pmsSvc")
	private PmsSvc pmsSvc;
	
	@GetMapping(value="/download/tableLayout.do")
	public void tableLayout(ModelMap model, RequestParamMap paramMap, HttpServletResponse response, HttpServletRequest request) {
        // 파일명 및 Content Type 설정
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        String fileName = "Table Layout";
        
        try {
			fileName = new String("테이블 레이아웃".getBytes("KSC5601"), "8859_1");
		} catch (UnsupportedEncodingException e) {
		}
        response.setHeader("Content-Disposition", "attachment; filename="+fileName+".xlsx");

        // 엑셀 워크북 및 시트 생성
        Workbook workbook = new XSSFWorkbook();
        XSSFSheet sheet = (XSSFSheet) workbook.createSheet("테이블 레이아웃");

        downLoadSvc.entityColumList(model, paramMap);
		SqlResultList<SqlResultMap<String, Object>> tables = (SqlResultList<SqlResultMap<String, Object>>) model.getAttribute("tables");
		SqlResultList<SqlResultMap<String, Object>> columns = (SqlResultList<SqlResultMap<String, Object>>) model.getAttribute("columns");
		SqlResultList<SqlResultMap<String, Object>> indexs = (SqlResultList<SqlResultMap<String, Object>>) model.getAttribute("indexs");

		MapHasList<String, ArrayList<SqlResultMap<String, Object>>> tableColumns = new MapHasList("ENTITY_ID", columns);
		MapHasList<String, ArrayList<SqlResultMap<String, Object>>> tableIndexs = new MapHasList("ENTITY_ID", indexs);

		int rowIdx = 0;
		
		
        // 헤더 작성
        Row row = null;
        Cell cell = null;
        
       	String [] titles = new String[] {"No", "컬럼명", "속성명", "데이터 타입", "PK여부", "NOT NULL", "기본값", "FK", "비고"};
    	String [] cols = new String[] {"RNUM", "COLMN_NM", "ATTR_NM", "DATA_TYPE", "PK_YN", "NOTNULL_YN", "DEFAULT_VAL", "FK_YN", "COLMN_DESC"};
       	
        for( SqlResultMap<String, Object> table : tables ) {
        	row = sheet.createRow(rowIdx++);
        	
            row = sheet.createRow(rowIdx++);
            
        	cell = ExcelUtil.createCell(row, "A");
        	cell.setCellStyle(createHeaderCellStyle(workbook));
        	cell.setCellValue("ENTITY 명");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "A", "B", true);
        	
        	cell = ExcelUtil.createCell(row, "C");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "C", "D", true);
        	cell.setCellStyle(createDataCellStyle(workbook, "L"));
        	cell.setCellValue(table.getString("ENTITY_NM"));
        	
        	cell = ExcelUtil.createCell(row, "E");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "E", "F", true);
        	cell.setCellStyle(createHeaderCellStyle(workbook));
        	cell.setCellValue("테이블 명");
        	cell = ExcelUtil.createCell(row, "G");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "G", "I", true);
        	cell.setCellStyle(createDataCellStyle(workbook, "L"));
        	cell.setCellValue(table.getString("TABLE_NM"));
        	
        	row = sheet.createRow(rowIdx++);
        	
        	cell = ExcelUtil.createCell(row, "A");
        	cell.setCellStyle(createHeaderCellStyle(workbook));
        	cell.setCellValue("ENTITY 설명");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "A", "B", true);
        	
        	cell = ExcelUtil.createCell(row, "C");
        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "C", "I", true);
        	cell.setCellStyle(createDataCellStyle(workbook, "L"));
        	cell.setCellValue(table.getString("TABL_DESC"));
        	
        	ArrayList<SqlResultMap<String, Object>> columnsInTable = tableColumns.get(table.getString("ENTITY_ID"));
        	
         	// 컬럼 목록 Title
    		row = sheet.createRow(rowIdx++);
        	for( int i=0; i<titles.length; i++ ) {
            	cell = ExcelUtil.createCell(row, i);
            	cell.setCellStyle(createHeaderCellStyle(workbook));
            	cell.setCellValue(titles[i]);
        	}
        	
        	// 컬럼 목록 data
        	for( SqlResultMap<String, Object> column : columnsInTable ) {
        		row = sheet.createRow(rowIdx++);
        		
        		for( int i=0; i<cols.length; i++ ) {
        			cell = ExcelUtil.createCell(row, i);
        			if( i==1 || i==2) {
        				cell.setCellStyle(createDataCellStyle(workbook, "L"));
        			} else {
        				cell.setCellStyle(createDataCellStyle(workbook));
        			}
        			cell.setCellValue(column.getString(cols[i]));
        		}
        	}
        	
        	// Index
        	ArrayList<SqlResultMap<String, Object>> indexsInTable = tableIndexs.get(table.getString("ENTITY_ID"));
        	
        	if( indexsInTable !=null && indexsInTable.size() > 0) {
	        	for( SqlResultMap<String, Object> index : indexsInTable ) {
	        		row = sheet.createRow(rowIdx++);
	        		
		        	cell = ExcelUtil.createCell(row, "A");
		        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "A", "B", true);
		        	cell.setCellStyle(createHeaderCellStyle(workbook));
		        	cell.setCellValue("INDEX 명");
		        	
		        	cell = ExcelUtil.createCell(row, "C");
		        	cell.setCellStyle(createDataCellStyle(workbook, "L"));
		        	cell.setCellValue(index.getString("INDX_NM"));
		        	
		        	cell = ExcelUtil.createCell(row, "D");
		        	cell.setCellStyle(createHeaderCellStyle(workbook));
		        	cell.setCellValue("INDEX 컬럼");

		        	cell = ExcelUtil.createCell(row, "E");
		        	ExcelUtil.mergeCell(sheet, rowIdx-1, rowIdx-1, "E", "I", true);
		        	cell.setCellStyle(createDataCellStyle(workbook, "L"));
		        	cell.setCellValue(index.getString("INDEX_COL"));
	        	}
        	}
        }

        for (int i = 0; i<cols.length;i++) {
            sheet.autoSizeColumn(i);
        }
        if( sheet.getColumnWidth(cols.length-1) < 5000) {
        	sheet.setColumnWidth(cols.length-1, 5000);
        }
        
        
        // 엑셀 파일 출력
        try {
			workbook.write(response.getOutputStream());
	        workbook.close();
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    }

	
	@GetMapping(value="/download/word.do")
	public void downloadWord(ModelMap model, RequestParamMap paramMap, HttpServletResponse response, HttpServletRequest request) {
        // 파일명 및 Content Type 설정
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        String fileName = "Table Layout";
        
        try {
			fileName = new String("ERD 단어".getBytes("KSC5601"), "8859_1");
		} catch (UnsupportedEncodingException e) {
		}
        response.setHeader("Content-Disposition", "attachment; filename="+fileName+".xlsx");

        // 엑셀 워크북 및 시트 생성
        Workbook workbook = new XSSFWorkbook();
        XSSFSheet sheet = (XSSFSheet) workbook.createSheet("단어");

        downLoadSvc.downloadWord(model, paramMap);
		SqlResultList<SqlResultMap<String, Object>> words = (SqlResultList<SqlResultMap<String, Object>>) model.getAttribute("words");

		int rowIdx = 0;
		
		
        // 헤더 작성
        Row row = null;
        Cell cell = null;
        
       	String [] titles = new String[] {"No", "단어(논리)", "약어(물리)", "ENGLISH(영단어)", "단어설명"};
    	String [] cols = new String[] {"RNUM", "WORD", "ABBR", "ENGLISH", "WORD_DESC"};

     	// 컬럼 목록 Title
		row = sheet.createRow(rowIdx++);
    	for( int i=0; i<titles.length; i++ ) {
        	cell = ExcelUtil.createCell(row, i);
        	cell.setCellStyle(createHeaderCellStyle(workbook));
        	cell.setCellValue(titles[i]);
    	}

    	int r=1;
        for( SqlResultMap<String, Object> word : words ) {
    		row = sheet.createRow(rowIdx++);
			cell = ExcelUtil.createCell(row, 0);
			cell.setCellStyle(createDataCellStyle(workbook));
			cell.setCellValue(r++);
			
    		for( int i=1; i<cols.length; i++ ) {
    			cell = ExcelUtil.createCell(row, i);
				cell.setCellStyle(createDataCellStyle(workbook));
    			cell.setCellValue(word.getString(cols[i]));
    		}
    	}


        for (int i = 0; i<cols.length;i++) {
            sheet.autoSizeColumn(i);
        }
        if( sheet.getColumnWidth(cols.length-1) < 5000) {
        	sheet.setColumnWidth(cols.length-1, 5000);
        }
        
        
        // 엑셀 파일 출력
        try {
			workbook.write(response.getOutputStream());
	        workbook.close();
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    }
	
	
	@GetMapping(value="/download/menu.do")
	public void downloadMenu(ModelMap model, RequestParamMap paramMap, HttpServletResponse response, HttpServletRequest request) {
        // 파일명 및 Content Type 설정
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        String fileName = "Table Layout";
        
        try {
			fileName = new String("메뉴 목록".getBytes("KSC5601"), "8859_1");
		} catch (UnsupportedEncodingException e) {
		}
        response.setHeader("Content-Disposition", "attachment; filename="+fileName+".xlsx");
        
        // 엑셀 워크북 및 시트 생성
        Workbook workbook = new XSSFWorkbook();
        XSSFSheet sheet = (XSSFSheet) workbook.createSheet("단어");

        
        pmsSvc.dataMenus(model, paramMap);
		SqlResultList<SqlResultMap<String, Object>> menus = (SqlResultList<SqlResultMap<String, Object>>) model.getAttribute("menus");

		int rowIdx = 0;
		
		
        // 헤더 작성
        Row row = null;
        Cell cell = null;
        
       	String [] titles = new String[] {"단계", "메뉴1단계 코드", "메뉴1단계 명", "메뉴2단계 코드", "메뉴2단계 명", "메뉴3단계 코드", "메뉴3단계 명", "난이도", "우선순위", "소용예정일", "참여자명", "계획시작일자", "계획종료일자", "실행시작일자", "실행종료일자", "상태명", "비고" };
    	String [] cols = new String[] {"STEP_NM", "MENU1_ID", "MENU1_NM", "MENU2_ID", "MENU2_NM", "MENU_ID", "MENU3_NM", "DIFF_LEVEL", "PRIOR_LEVEL", "REQ_DAY_CNT", "USR_NM", "PLAN_START_YMD_WITH_HALF", "PLAN_END_YMD_WITH_HALF", "ACTUAL_START_YMD_WITH_HALF", "ACTUAL_END_YMD_WITH_HALF", "STATUS_NM", "MEMO"};

     	// 컬럼 목록 Title
		row = sheet.createRow(rowIdx++);
    	for( int i=0; i<titles.length; i++ ) {
        	cell = ExcelUtil.createCell(row, i);
        	cell.setCellStyle(createHeaderCellStyle(workbook));
        	cell.setCellValue(titles[i]);
    	}

    	for( SqlResultMap<String, Object> menu : menus ) {
    		row = sheet.createRow(rowIdx++);
			
    		for( int i=0; i<cols.length; i++ ) {
    			cell = ExcelUtil.createCell(row, i);
				cell.setCellStyle(createDataCellStyle(workbook));
    			cell.setCellValue(menu.getString(cols[i]));
    		}
    	}


        for (int i = 0; i<cols.length;i++) {
            sheet.autoSizeColumn(i);
        }
        if( sheet.getColumnWidth(cols.length-1) < 5000) {
        	sheet.setColumnWidth(cols.length-1, 5000);
        }
        
        
        // 엑셀 파일 출력
        try {
			workbook.write(response.getOutputStream());
	        workbook.close();
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    }
	
	
    private CellStyle createHeaderCellStyle(Workbook workbook) {
		CellStyle headerStyle = workbook.createCellStyle();
		headerStyle.setAlignment(HorizontalAlignment.CENTER);
		headerStyle.setVerticalAlignment(VerticalAlignment.CENTER);
		headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		headerStyle.setFillForegroundColor(HSSFColor.HSSFColorPredefined.GREY_25_PERCENT.getIndex());

		headerStyle.setBorderBottom(BorderStyle.THIN);
		headerStyle.setBorderTop(BorderStyle.THIN);
		headerStyle.setBorderRight(BorderStyle.THIN);
		headerStyle.setBorderLeft(BorderStyle.THIN);
		
		Font font = workbook.createFont();
        font.setBold(true);
        headerStyle.setFont(font);
        return headerStyle;
    }
 
    private CellStyle createDataCellStyle(Workbook workbook) {

		return createDataCellStyle(workbook, "C", "C");
    }
    
    private CellStyle createDataCellStyle(Workbook workbook, String hAlign) {

		return createDataCellStyle(workbook, hAlign, "C");
    }
    
    private CellStyle createDataCellStyle(Workbook workbook, String hAlign, String vAlign) {
		CellStyle dataStyle = workbook.createCellStyle();
		if( "L".equals(hAlign) || "l".equals(hAlign)) {
			dataStyle.setAlignment(HorizontalAlignment.LEFT);
		} else if( "R".equals(hAlign) || "r".equals(hAlign)) {
			dataStyle.setAlignment(HorizontalAlignment.RIGHT);
		} else {
			dataStyle.setAlignment(HorizontalAlignment.CENTER);
		} 

		if( "T".equals(hAlign) || "t".equals(hAlign)) {
			dataStyle.setVerticalAlignment(VerticalAlignment.TOP);
		} else if( "B".equals(hAlign) || "b".equals(hAlign)) {
			dataStyle.setVerticalAlignment(VerticalAlignment.BOTTOM);
		} else {
			dataStyle.setVerticalAlignment(VerticalAlignment.CENTER);
		} 
		
		dataStyle.setBorderBottom(BorderStyle.THIN);
		dataStyle.setBorderTop(BorderStyle.THIN);
		dataStyle.setBorderRight(BorderStyle.THIN);
		dataStyle.setBorderLeft(BorderStyle.THIN);

		return dataStyle;
    }
    
    
    /*
		
		ExcelUtil excelUtil = new ExcelUtil();
		
		List<String> field = new ArrayList<String>();
		
		field.add("COLMN_NM");
		field.add("ATTR_NM");
		field.add("DATA_TYPE");
		field.add("PK_YN");
		field.add("NOTNULL_YN");
		field.add("DEFAULT_VAL");
		field.add("FK_COLMN_NM");
		
		try {
			excelUtil.createDownloadExcel(request, "테이블명세서.xlsx", field, datas, null);
		} catch (IOException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
	}
	*/


}
