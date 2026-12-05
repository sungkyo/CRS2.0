package egovframework.ionsoft.co.kr.core;

import java.io.File;
import java.io.FileInputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;

import org.apache.poi.hssf.usermodel.HSSFCell;
import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.poifs.filesystem.POIFSFileSystem;
import org.apache.poi.xssf.usermodel.XSSFCell;
import org.apache.poi.xssf.usermodel.XSSFRow;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : ExcelUploadManager.java
 * 작성날짜 : 2016. 4. 25.
 * 처리업무 : 엑셀 업로드 xls 또는 xlsx 파일 업로드 데이터 읽기까지 가능
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */
public class ExcelUploadManager {
	private static int readLine = 1;
	
	private static String FileXlsx = EgovProperties.getPathProperty("excel.file.xlsx");
	
	/**
	 * 엑셀데이터 반환
	 * @param excelFile
	 * @return
	 * @throws Exception
	 */
	public static ArrayList<HashMap> getExcelDataList(String excelFile, LinkedHashMap<Integer, String> excelMap) throws Exception{
		ArrayList resultList = null;
		try{
			if(excelFile.lastIndexOf(FileXlsx) > 0){
				resultList = getExcelXSSFWork(excelFile, excelMap);
			}else{
				resultList = getExcelHSSFWork(excelFile, excelMap);
			}
		} catch (Exception ex){
			ex.printStackTrace();
		} finally {
			deleteFile(excelFile); //첨부파일삭제
		}
		
		return resultList;
	}
	
	/**
	 * 엑셀 상위버전 데이터반환
	 * @param excelFile
	 * @return
	 * @throws Exception
	 */
	private static ArrayList getExcelXSSFWork(String excelFile, LinkedHashMap<Integer, String> excelMap) throws Exception{
		ArrayList 		list 		= null;
		XSSFWorkbook 	workBook 	= null;
		XSSFSheet		sheet		= null;
		XSSFRow			row			= null;
		XSSFCell 		cell		= null;
		HashMap			dbox		= null;
		
		String cellValue = "";
		int celIndex = 1;
		boolean addFlag = false;
		try{
			list = new ArrayList();
			
			workBook = new XSSFWorkbook(new FileInputStream(new File(excelFile)));
			
			sheet = workBook.getSheetAt(0);
			
			for(int i=readLine; i<sheet.getPhysicalNumberOfRows(); i++){
				row = sheet.getRow(i);
				dbox = new HashMap();
				addFlag = false;
				int cellCnt = row.getLastCellNum();
				int emptyValCnt = 0;
				for(int j=0; j<row.getLastCellNum(); j++){
					
					cell = row.getCell(j);
					
					cellValue = "";
					if( cell != null ){
						
						switch (cell.getCellType()) {
							case XSSFCell.CELL_TYPE_FORMULA:
								cellValue = cell.getCellFormula();
								break;
								
							case XSSFCell.CELL_TYPE_NUMERIC:
								cellValue = String.valueOf(cell.getNumericCellValue());
								break;
								
							case XSSFCell.CELL_TYPE_STRING:
								cellValue = cell.getStringCellValue();
								break;
								
							default:
								cellValue = "";
						}
					}
					
					if( excelMap == null ){
						addFlag = true;
						dbox.put("col"+celIndex, cellValue);
					}else{
						if(excelMap.get(j+1) != null){
							addFlag = true;
							dbox.put(excelMap.get(j+1), cellValue);
						}
					}
					
					if("".equals(cellValue)) {
						emptyValCnt++;
					}
					if(j==cellCnt-1) {
						if(cellCnt == emptyValCnt) {
							addFlag = false;
						}
					}
					celIndex++;
				}
				if(addFlag){
					list.add(dbox);
				}
			}
			
			
		} catch (Exception ex){
			ex.printStackTrace();
		} finally {
			if( workBook != null ){ try{ workBook = null; }catch(Exception e){} }
		}
		return list;
	}
	
	/**
	 * 엑셀 97-2003버전 데이터반환
	 * @param excelFile
	 * @return
	 * @throws Exception
	 */
	private static ArrayList getExcelHSSFWork(String excelFile, LinkedHashMap<Integer, String> excelMap) throws Exception{
		ArrayList 		list 		= null;
		HSSFWorkbook 	workBook 	= null;
		HSSFSheet		sheet		= null;
		HSSFRow			row			= null;
		HSSFCell 		cell		= null;
		HashMap			dbox		= null;
		
		String cellValue = "";
		int celIndex = 1;
		try{
			list = new ArrayList();
			
			POIFSFileSystem fileSystem = new POIFSFileSystem(new FileInputStream(new File(excelFile)));

			workBook = new HSSFWorkbook(fileSystem);
			
			sheet = workBook.getSheetAt(0);
			
			for(int i=readLine; i<sheet.getPhysicalNumberOfRows(); i++){
				row = sheet.getRow(i);
				dbox = new HashMap();
				
				for(int j=0; j<row.getLastCellNum(); j++){
					
					cell = row.getCell(j);
					
					cellValue = "";
					if( cell != null ){
						
						switch (cell.getCellType()) {
							case XSSFCell.CELL_TYPE_FORMULA:
								cellValue = cell.getCellFormula();
								break;
								
							case XSSFCell.CELL_TYPE_NUMERIC:
								cellValue = String.valueOf(cell.getNumericCellValue());
								break;
								
							case XSSFCell.CELL_TYPE_STRING:
								cellValue = cell.getStringCellValue();
								break;
								
							default:
								cellValue = "";
						}
					}
					
					if( excelMap == null ){
						dbox.put("col"+celIndex, cellValue);
					}else{
						dbox.put(excelMap.get(j+1), cellValue);
					}
					celIndex++;
				}
				list.add(dbox);
			}
			
		} catch (Exception ex){
			ex.printStackTrace();
		} finally {
			if( workBook != null ){ try{ workBook = null; }catch(Exception e){} }
		}
		return list;
	}
	
	
	/**
	 * 파일삭제
	 * @param filePath
	 * @throws Exception
	 */
	public static void deleteFile(String filePath) throws Exception { 
        try { 
        	
            if(!"".equals(filePath)) { 
                File f = new File(filePath);
                if(f.exists()) { 
                    f.delete();
                }
            }
        } catch(Exception ex ) { 
            ex.printStackTrace();
        }
    }
	
	/**
	 * 엑셀첫번째 로우 설정
	 * @param row
	 * @throws Exception
	 */
	public static void setReadLine(int row) throws Exception{
		readLine = row;
	}
}
