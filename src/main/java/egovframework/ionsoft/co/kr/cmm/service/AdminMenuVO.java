package egovframework.ionsoft.co.kr.cmm.service;

import java.io.Serializable;

import egovframework.ionsoft.co.kr.core.EgovStringUtil;

/**
 * 프로젝트명 : benz_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.service
 * 파일명 : AdminMenuVO.java
 * 작성날짜 : 2015. 9. 15.
 * 처리업무 : 운영자 메뉴 vo
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */

@SuppressWarnings("serial")
public class AdminMenuVO implements Serializable{
	
	/**menu 코드*/
	private String menu_id = "";
	
	/**상위코드*/
	private String menu_upper = "";
	
	/**메뉴 명*/
	private String menu_nm = "";
	
	/**메뉴 링크*/
	private String menu_link = "";
	
	/**메뉴 target*/
	private String menu_target = "";
	
	/**메뉴 레벨*/
	private int menu_levels = 0;

	public String getMenu_id() {
		return EgovStringUtil.nullChk(menu_id);
	}

	public void setMenu_id(String menu_id) {
		this.menu_id = menu_id;
	}

	public String getMenu_upper() {
		return EgovStringUtil.nullChk(menu_upper);
	}

	public void setMenu_upper(String menu_upper) {
		this.menu_upper = menu_upper;
	}

	public String getMenu_nm() {
		return EgovStringUtil.nullChk(menu_nm);
	}

	public void setMenu_nm(String menu_nm) {
		this.menu_nm = menu_nm;
	}

	public String getMenu_link() {
		return EgovStringUtil.nullChk(menu_link);
	}

	public void setMenu_link(String menu_link) {
		this.menu_link = menu_link;
	}

	public String getMenu_target() {
		return EgovStringUtil.nullChk(menu_target);
	}

	public void setMenu_target(String menu_target) {
		this.menu_target = menu_target;
	}

	public int getMenu_levels() {
		return menu_levels;
	}

	public void setMenu_levels(int menu_levels) {
		this.menu_levels = menu_levels;
	}

	@Override
	public String toString() {
		return "AdminMenuVO [menu_id=" + menu_id + ", menu_upper=" + menu_upper
				+ ", menu_nm=" + menu_nm + ", menu_link=" + menu_link
				+ ", menu_target=" + menu_target + ", menu_levels="
				+ menu_levels + ", getMenu_id()=" + getMenu_id()
				+ ", getMenu_upper()=" + getMenu_upper() + ", getMenu_nm()="
				+ getMenu_nm() + ", getMenu_link()=" + getMenu_link()
				+ ", getMenu_target()=" + getMenu_target()
				+ ", getMenu_levels()=" + getMenu_levels() + ", getClass()="
				+ getClass() + ", hashCode()=" + hashCode() + ", toString()="
				+ super.toString() + "]";
	}
	
}