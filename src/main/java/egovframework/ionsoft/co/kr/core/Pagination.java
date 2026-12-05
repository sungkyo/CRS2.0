package egovframework.ionsoft.co.kr.core;

import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : Pagination.java
 * 작성날짜 : 2015. 7. 1.
 * 처리업무 : 페이징처리 Pagination
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class Pagination {

	/**페이지 번호*/
	private int pageNo = 1;
	
	/**페이지당 로우 갯수*/
	private int pageSize = 10;
	
	/**전체 갯수*/
	private long totalCnt = 0L;
	
	/**정렬 필드*/
	private String orderFild = "";
	
	/**오름차순 내림차순*/
	private String orderBy = "";
	
	private Map<String, Object> items = new HashMap<String, Object>();
	
	public String getOrderFild() {
		return orderFild;
	}

	public void setOrderFild(String orderFild) {
		this.orderFild = orderFild;
	}

	public String getOrderBy() {
		return orderBy;
	}

	public void setOrderBy(String orderBy) {
		this.orderBy = orderBy;
	}

	public int getPageNo() {	
		return pageNo;
	}
	
	public void setPageNo(int pageNo) {
		this.pageNo = pageNo;
	}
	
	public void setTotalCnt(long totalCnt) {
		this.totalCnt = totalCnt;
	}
	
	public int getPageSize() {
		return pageSize;
	}

	public void setPageSize(int pageSize) {
		this.pageSize = pageSize;
	}
	
	public long getTotalElements() {

		return this.totalCnt;
	}
	
	public int getNumber() {

		return this.getPageNo();
	}	
	
	public int getSize() {

		return  this.getPageSize();
	}	
	
	public int getTotalPages() {

		return getSize() == 0 ? 0 : (int) Math.ceil((double) totalCnt / (double) getSize());
	}
	
	public boolean hasPreviousPage() {

		return getNumber() > 1;
	}
	
	public void addItem(String name, Object value) {
		this.items.put(name, value);
	}

	public Object getItem(String name) {
		return items.get(name);
	}
	
	public Map<String, Object> getItems() {
		return items;
	}

	public void setItems(Map<String, Object> items) {
		this.items = items;
	}
	
	public String getHttpQueryStrings() {
		StringBuilder builder = new StringBuilder();
		Iterator<String> itemNames = this.getItems().keySet().iterator();
		while (itemNames.hasNext()) {
			String itemName = itemNames.next();
			String itemValue = this.getItem(itemName) == null ? "" : this.getItem(itemName).toString();
			builder.append(itemName).append("=").append(itemValue).append("&");
		}

		return builder.toString();
	}
	
}
