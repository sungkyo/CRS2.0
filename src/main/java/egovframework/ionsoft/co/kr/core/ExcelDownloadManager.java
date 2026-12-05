package egovframework.ionsoft.co.kr.core;

import java.io.OutputStream;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;

import javax.servlet.http.HttpServletResponse;

import org.apache.poi.hssf.util.HSSFColor;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFFont;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import org.apache.poi.hssf.usermodel.HSSFCellStyle;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : ExcelDownloadManager.java
 * 작성날짜 : 2016. 4. 27.
 * 처리업무 : 엑셀 파일 만들기 
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */
public class ExcelDownloadManager {
	
	private static boolean rowView = true;
	
	/**
	 * 엑셀출력
	 * @param response
	 * @param list
	 * @param excelMap
	 * @param fileName
	 * @throws Exception
	 */
	public static void printExcel(HttpServletResponse response, ArrayList list, LinkedHashMap<String, String> excelMap, String fileName) throws Exception{
		Iterator<String> keys 	= null;
		Workbook 		 xlsxWb = null;
		HashMap 		 dbox 	= null;
		Row 			 row 	= null;
        Cell 			 cell 	= null;
        
        String key = "";
        int rowIndex = 0;
        int cellIndex = 0;
		try{

			// Workbook 생성
	        xlsxWb = new XSSFWorkbook(); // Excel 2007 이상
	 
	        // Sheet 생성
	        Sheet sheet = xlsxWb.createSheet();
	        
	        // Cell 스타일 생성
	        CellStyle cellStyle = setCellStyle(xlsxWb);
	        
	        /** 헤더 **/
	        row = sheet.createRow(rowIndex++);
	        
	        if(rowView){
	        	cell = row.createCell(cellIndex++);
	        	cell.setCellValue("No");
	        	cell.setCellStyle(cellStyle); // 셀 스타일 적용
	        }
	        
	        keys = excelMap.keySet().iterator();
	        while( keys.hasNext() ){
	        	key = keys.next();
	        	
	        	String c_value = excelMap.get(key);
	        	int passCell = -1;
	        	
	        	
	        	//셀 합병
	        	if(key.equals("d_mtest")){
	        		sheet.addMergedRegion(new CellRangeAddress(0,0,cellIndex, cellIndex+1));
	        		passCell = cellIndex+1;
	        		
	        	}else if(key.equals("d_ftest")){
	        		sheet.addMergedRegion(new CellRangeAddress(0,0,cellIndex, cellIndex+1));
	        		passCell = cellIndex+1;
	        	}else if(key.equals("d_report")){
	        		sheet.addMergedRegion(new CellRangeAddress(0,0,cellIndex, cellIndex+1));
	        		passCell = cellIndex+1;
	        	}
	        	
	        	//합병된 셀의 2번째 셀은 그냥 넘어간다.
	        	if(cellIndex+2 == passCell){
	        		cellIndex++;
	        		
	        	}else{
	        		cell = row.createCell(cellIndex++);
		        	cell.setCellValue(excelMap.get(key));
		        	cell.setCellStyle(cellStyle); // 셀 스타일 적용
		        	
	        	}
	        }
	        
	        /** 헤더 **/
	        
	        
	        if(list != null && list.size() > 0){
	        	for(int i=0; i<list.size(); i++){
	        		dbox = (HashMap)list.get(i);
	        		
	        		row = sheet.createRow(rowIndex++);
	        		cellIndex = 0;
	        		
	        		/** No **/
	        		if(rowView){
	        			cell = row.createCell(cellIndex++);
	        			cell.setCellValue(list.size() - i);
	        		}
	        		/** No **/
	        		
	        		keys = excelMap.keySet().iterator();
	        		while( keys.hasNext() ){
	        			key = keys.next();
	        			cell = row.createCell(cellIndex++);
	        	        cell.setCellValue((String)dbox.get(key));
	        	        cell.setCellType(Cell.CELL_TYPE_STRING);
	        	        
	        		}
	        	}
	        	
	        }else{
	        	
	        	cellStyle = xlsxWb.createCellStyle();
	        	cellStyle.setAlignment(HSSFCellStyle.ALIGN_CENTER);
	        	
	        	row = sheet.createRow(rowIndex++);
	        	
	        	int lastCol = excelMap.keySet().size();
	        	if(!rowView) lastCol -= 1;
	        	
	        	sheet.addMergedRegion(new CellRangeAddress(1, 1, 0, lastCol)); 
	        	
	        	cell = row.createCell(0);
	        	cell.setCellValue("조회된 내용이 없습니다.");
	        	cell.setCellStyle(cellStyle);
	        }
	        
	        // excel 파일 저장
	        createExcel(response, xlsxWb, fileName);
		} catch (Exception ex){
			ex.printStackTrace();
		} finally {
        	if ( xlsxWb != null ) { try { xlsxWb = null; } catch ( Exception e10 ) { } }
        }
	}
	
	
	/**
	 * 헤더 셀스타일 지정
	 * @param xlsxWb
	 * @return
	 * @throws Exception
	 */
	public static CellStyle setCellStyle(Workbook xlsxWb) throws Exception{
		 // Cell 스타일 생성
        CellStyle cellStyle = xlsxWb.createCellStyle();
         
        // 줄 바꿈
        cellStyle.setWrapText(true);
         
        //헤더 폰트설정
        XSSFFont font = (XSSFFont)xlsxWb.createFont();
        font.setColor(HSSFColor.WHITE.index);
        font.setBold(true);
        
        // Cell 색깔, 무늬 채우기
        cellStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
        cellStyle.setFillForegroundColor(HSSFColor.DARK_TEAL.index);
        cellStyle.setAlignment(HSSFCellStyle.ALIGN_CENTER);
        cellStyle.setFont(font);
        
        return cellStyle;
	}
	
	
	
	/**
	 * excel 파일 생성
	 * @param response
	 * @param xlsxWb
	 * @param fileName
	 * @throws Exception
	 */
	public static void createExcel(HttpServletResponse response, Workbook xlsxWb, String fileName) throws Exception{
		OutputStream os = null;
		try {
//			fileName = new String(fileName.getBytes("EUC-KR"), "ISO-8859-1");
			
			fileName = URLEncoder.encode(fileName, "UTF-8"); 
			
			response.setContentType("application/x-msdownload");
			response.setHeader("Content-Transfer-Encoding", 	"binary");
			response.setHeader("Content-Disposition", 			"attachment;filename="+fileName+".xlsx"+";");
			response.setHeader("Pragma", 						"no-cache;");
			response.setHeader("Expires", 						"-1");
			
			os = response.getOutputStream();
			xlsxWb.write(os);

        } catch (Exception ex) {
            ex.printStackTrace();
        } finally {
        	if( os != null ) { try{ os.close(); }catch(Exception e10){} }
        	if( xlsxWb != null ) { try{ xlsxWb = null; }catch(Exception e10){} }
		}
	}
	
	/**
	 * 로우카운트를 출력하지 않음
	 * @param flag
	 * @throws Exception
	 */
	public static void removeRowcount() throws Exception{
		try{
			rowView = false;
		}catch(Exception ex){}
	}
}
