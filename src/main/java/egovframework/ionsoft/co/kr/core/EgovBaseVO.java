package egovframework.ionsoft.co.kr.core;


/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : EgovBaseVO.java
 * 작성날짜 : 2016. 6. 15.
 * 처리업무 : 
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class EgovBaseVO {
	
	/** 현재 페이지 */
	private int pageNo = 1;
	/** 전체 페이지 수 */
	private int totalPage = 0;
	/** 전체 레코드 수 */
	private int totalCnt = 0;
	/** 1 페이지에 추력되는 레코드 수 */
	private int scale = EgovNumberUtil.getInt(EgovProperties.getPathProperty("page.default.scale"));
	
	/** row no */
	private int rowNo = 0;

	public int getPageNo() {
		return pageNo;
	}
//	public void setPageNo(int pageNo) {
//		this.pageNo = pageNo;
//	}

	public void setPageNo(String pageNo) {
		if (pageNo == null || pageNo.trim().equals("")) {
			this.pageNo = 1;
		}
		try {
			this.pageNo = Integer.parseInt(pageNo);
		} catch (NumberFormatException e) {
		}
	}

	public int getTotalPage() {
		return totalPage;
	}

	public void setTotalPage(int totalPage) {
		this.totalPage = totalPage;
	}

	public int getTotalCnt() {
		return totalCnt;
	}

	public void setTotalCnt(int totalCnt) {
		this.totalCnt = totalCnt;
	}

	public int getScale() {
		return scale;
	}

	public void setScale(int scale) {
		this.scale = scale;
	}

	public int getRowNo() {
		return rowNo;
	}

	public void setRowNo(int rowNo) {
		this.rowNo = rowNo;
	}
}
