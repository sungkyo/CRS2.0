/**
 * File Name   : DateUtil.java
 * Description : 
 * 
 *---------------------------------------------------------------------------
 * Copyright (c) 2010 by DATAMATION co.
 * All rights reserved.
 *---------------------------------------------------------------------------
 * DATE                  AUTHOR               DESCRIPTION
 *---------------------------------------------------------------------------
 * 2010. 3. 22.          김언령                   Initialize 
 */

package egovframework.ionsoft.co.kr.cmm.util;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.PropertyResourceBundle;

import org.apache.commons.lang.StringUtils;
import org.apache.commons.validator.DateValidator;
import org.apache.log4j.Logger;

/**
 * 날짜관련 유틸
 * @author P710001
 *
 */
public class DateUtil {

	/** 테스트 기준일 설정 파일 */
	private static final String DATEUTIL_CONF = "/config/TestDate.properties";
	/** 테스트 기준일 설정 파일명 키 */
	private static final String KEY_TESTDATE_CONF = "testDateConf";
	/** 테스트 기준일 설정 항목 키 */
	private static final String KEY_TESTDATE = "testDate";
	
	/** YYYYMMDD 형식의 일자에서의 월 데이터 시작 인텍스 */
	public static final int IDX_MONTH_START = 4;
	/** YYYYMMDD 형식의 일자에서의 일 데이터 시작 인텍스 */
	public static final int IDX_DAY_START = 6;
	/** YYYYMMDD 형식 일자의 문자열 길이 */
	public static final int LEN_DATE = 8;
	
	/** HHMMDD 형식의 시각 데이터 시 시작 인텍스 */
	public static final int IDX_MINUTE_START = 2;
	/** HHMMDD 형식의 시각  분 시작 인텍스 */
	public static final int IDX_SECOND_START = 4;
	/** HHMMDD 형식의 시각 문자열 길이 */
	public static final int LEN_TIME = 6;
	
	/** 로거 */
	private static Logger logger = Logger.getLogger(DateUtil.class);
	
	/**
	 * 현재날짜를 리턴한다.
	 * @return 현재날짜
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	public static String getCurrentDateStr() throws IOException {
		
		//현재날짜
		String currentDate = getTestDate();
		
		//테스트 기준일이 설정되지 않은 경우에는 시스템 일자를 리턴한다.
		if (StringUtils.isEmpty(currentDate)) {
			Date date = new Date();
			DateFormat dateFmt = new SimpleDateFormat("yyyyMMdd");
			currentDate = dateFmt.format(date);
		}
		
		return currentDate;
	}

	/**
	 * 현재날짜를 리턴한다.
	 * @return 현재날짜
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	public static Date getCurrentDate() throws IOException {
		
		//현재날짜
		String currentDate = getTestDate();
		
		Calendar cal = Calendar.getInstance();
		
		if (StringUtils.isEmpty(currentDate)) {
			//테스트 기준일이 설정되지 않은 경우에는 시스템 일자를 리턴한다.
			Date date = new Date();
			cal.setTime(date);
			
		} else {
			//테스트 기준일이 설정되어 있는 경우에는 [기준일의 연월일 + 현재 시각]을 리턴한다.
			int iYear = Integer.parseInt(currentDate.substring(0, IDX_MONTH_START));					//연도
			int iMonth = Integer.parseInt(currentDate.substring(IDX_MONTH_START, IDX_DAY_START)) - 1;	//월(0 - 11)
			int iDay = Integer.parseInt(currentDate.substring(IDX_DAY_START));							//일
			cal.set(iYear, iMonth, iDay);
			
		}
		
		return cal.getTime();
	}

	/**
	 * 테스트 기준일을 리턴한다.
	 * @return 테스트기준일을 리턴한다. 테스트 기준일이 설정되어 있지 않거나 타당하지 않은 값이 설정된 경우 공백문자를 리턴한다.
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	private static String getTestDate() throws IOException {
		String dateUtilConf = "", testDate = "";
		InputStream dateUtilInStream = null;
		FileInputStream testDateInStream = null;
		
		try {
			dateUtilInStream = DateUtil.class.getResourceAsStream(DATEUTIL_CONF);
			if (dateUtilInStream == null) {
				return testDate;
			}
			
			PropertyResourceBundle dateUtilConfRsc = new PropertyResourceBundle(dateUtilInStream);
			dateUtilConf = dateUtilConfRsc.getString(KEY_TESTDATE_CONF);
			
			testDateInStream = new FileInputStream(new File(dateUtilConf));
			
			PropertyResourceBundle testDateConfRsc = new PropertyResourceBundle(testDateInStream);
			testDate = testDateConfRsc.getString(KEY_TESTDATE);
			
		} catch (Exception e) {
			logger.debug(e.getMessage(), e);
		} finally {
			if (dateUtilInStream != null) {
				try {
					dateUtilInStream.close();
				} catch (IOException ioe) {
					logger.error(ioe.getMessage(), ioe);
					throw ioe;
				}
			}
			if (testDateInStream != null) {
				try {
					testDateInStream.close();
				} catch (IOException ioe) {
					logger.error(ioe.getMessage(), ioe);
					throw ioe;
				}
			}
		}
		
		if (StringUtils.isNotEmpty(testDate) && !validateDate(testDate)) {
			testDate = "";
		}
		
		return testDate;
	}

	/**
	 * 날짜 형식이 YYYYMMDD형식인지 체크한다
	 * @param date YYYYMMDD형식의 일자 
	 * @return YYYYMMDD 형식을 따르는 경우는 true, 그 외의 경우는 false.
	 */
	public static boolean validateDate(String date) {
		
		DateValidator dateValidator = DateValidator.getInstance();
		boolean bRet = dateValidator.isValid(date, "yyyyMMdd", true);
		
		return bRet;
	}

	/**
	 * delimeter로 년,월,일을 구분해서 나눈다.
	 * 
	 * @param str HHMMSS로 구성되어 있는 String
	 * @param delimeter 구분자
	 * @return 구분자로 구분이 된 결과 값
	 */
	public static String formatDate(String str, String delimeter) {
		if (str == null || str.length() != LEN_DATE) {
			return "";
		}
		
		String convDelimeter = ((delimeter == null) ? "" : delimeter);

		StringBuffer buffer = new StringBuffer();

		buffer.append(str.substring(0, IDX_MONTH_START));
		buffer.append(convDelimeter);
		buffer.append(str.substring(IDX_MONTH_START, IDX_DAY_START));
		buffer.append(convDelimeter);
		buffer.append(str.substring(IDX_DAY_START, LEN_DATE));

		return buffer.toString();
	}

	/**
	 * delimeterO(.)로 년,월,일을 구분해서 나눈다.
	 * 
	 * @param str HHMMSS로 구성되어 있는 String
	 * @return 구분자(.)로 구분이 된 결과 값
	 */
	public static String formatDate(String str) {
		return formatDate(str, ".");
	}

	/**
	 * delimeter로 시,분,초 을 구분해서 나눈다.
	 * 
	 * @param str HHMMSS로 구성되어 있는 String
	 * @param delimeter 구분자
	 * @return 구분자로 구분이 된 결과 값
	 */
	public static String formatTime(String str, String delimeter) {
		if (str == null || str.length() != IDX_DAY_START) {
			return "";
		}
		
		String convDelimeter = ((delimeter == null) ? "" : delimeter);

		StringBuffer buffer = new StringBuffer();

		buffer.append(str.substring(0, IDX_MINUTE_START));
		buffer.append(convDelimeter);
		buffer.append(str.substring(IDX_MINUTE_START, IDX_SECOND_START));
		buffer.append(convDelimeter);
		buffer.append(str.substring(IDX_SECOND_START, LEN_TIME));

		return buffer.toString();
	}

	/**
	 * delimeter(:)로 시,분,초 을 구분해서 나눈다.
	 * 
	 * @param str HHMMSS로 구성되어 있는 String
	 * @return 구분자(:)로 구분이 된 결과 값
	 */
	public static String formatTime(String str) {
		return formatTime(str, ":");
	}
	
	public static String getCurrentTimeStr(){
		Date date = new Date();
		DateFormat dateFmt = new SimpleDateFormat("yyyyMMddhhmmss");
		return dateFmt.format(date); 
	}
	
	
	public static String getDate(Integer iday) {
		
		if(iday.equals(null))iday = 0;
		
		Calendar cal = Calendar.getInstance();
		cal.setTime(new Date());
		cal.add(Calendar.DATE, iday);
		
		DateFormat df = new SimpleDateFormat("yyyy-MM-dd");
		String strDate = df.format(cal.getTime());
		
		return strDate;
	}
	
	public static boolean isTimeout(String timeStr, long min){
		
		boolean isTimeout = true;
		long diffMin = min;
		Date cDate = new Date();
		DateFormat dateFmt = new SimpleDateFormat("yyyyMMddhhmmss");
		Date sDate;
		try {
			sDate = (Date) dateFmt.parse(timeStr);
			long diff = cDate.getTime() - sDate.getTime();
			diffMin = diff / (60 * 1000) % 60; 
		} catch (ParseException e) {
			e.printStackTrace();
		}
		
		if(diffMin < min)
			isTimeout = false;
		
		return isTimeout;
	}
	


	/**
	 *날짜(+시간)을 스트링으로 받어서 type 형태로 리턴한다.
	 *예)  getFormatDate("19991201","yyyy/MM/dd") -> "1999/12/01"
	 *    getFormatDate("19991201","yyyy-MM-dd") -> "1999-12-01"
	 *    getFormatDate("1999120112","yyyy-MM-dd HH") -> "1999-12-01 12"
	 *    getFormatDate("199912011200","yyyy-MM-dd HH:mm ss") -> "1999-12-01 12:00 00"
	 *    getFormatDate("19991231115959","yyyy-MM-dd-HH-mm-ss") -> "1999-12-31-11-59-59"
	 *@param date 날짜
	 *@param type 날짜타입
	 *@return result  변경된 날짜타입을 반환함
	 */
	public static String getFormatDate(String date, String type)  {

		if (date == null || type == null){
			return null;
		}

		String result="";
		int year=0;
		int month = 0;
		int day = 0;
		int hour = 0;
		int min = 0;
		int sec = 0;
		int length = date.length();

		try {

			if (length >= 4) {  

				if (length >= 4) {     
					year = Integer.parseInt(date.substring(0,4));
				}
				if (length >= 6) {     
					month= Integer.parseInt(date.substring(4,6)); 
				}
				if (length >= 8) {     
					day  = Integer.parseInt(date.substring(6,8));
				}
				if (length >= 10) {     
					hour = Integer.parseInt(date.substring(8,10));
				}
				if (length >= 12) {     
					hour = Integer.parseInt(date.substring(8,10));  
					min  = Integer.parseInt(date.substring(10,12));
				}                
				if (length >= 14) {     
					hour = Integer.parseInt(date.substring(8,10));
					min  = Integer.parseInt(date.substring(10,12));
					sec  = Integer.parseInt(date.substring(12,14));
				}       
				Calendar calendar=Calendar.getInstance();
				calendar.set(year,month-1,day,hour,min,sec);
				result = (new SimpleDateFormat(type)).format(calendar.getTime());
			}

		}catch (Exception e) {
			logger.error(e.getMessage());
		}
		return result;
	}

}
