package egovframework.ionsoft.co.kr.core;

import org.apache.commons.lang.SystemUtils;
import org.apache.commons.lang.builder.ToStringStyle;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : LogStyle.java
 * 작성날짜 : 2016. 6. 2.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class LogStyle extends ToStringStyle {
	private static final long serialVersionUID = -8983757839784631342L;
	LogStyle() {
		super();
		this.setContentStart("[");
		this.setFieldSeparator(",");
		this.setFieldSeparatorAtStart(false);
		this.setContentEnd("]");
	}
	
	public void append(StringBuffer buffer, String fieldName, Object value, Boolean fullDetail) {
		if (value != null) {
			super.append(buffer, fieldName, value, fullDetail);
		}
	}
}
