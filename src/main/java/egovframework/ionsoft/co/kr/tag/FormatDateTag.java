package egovframework.ionsoft.co.kr.tag;

import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.config.AutowireCapableBeanFactory;
import org.springframework.web.context.WebApplicationContext;
import org.springframework.web.servlet.tags.RequestContextAwareTag;

import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.common.service.CommonVO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.tag
 * 파일명 : FormatDateTag.java
 * 작성날짜 : 2016. 6. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
public class FormatDateTag extends RequestContextAwareTag {
	private static final long serialVersionUID = 7872915109935578415L;
	
	private String pattern = "";
	private String value = "";
	
	@Override
	protected int doStartTagInternal() throws Exception {
		StringBuilder content = new StringBuilder();
		content.append(value);
		
		pageContext.getOut().write(content.toString());

		return SKIP_BODY;
	}

	public String getPattern() {
		return org.apache.commons.lang.StringUtils.defaultString(pattern);
	}
	public void setPattern(String pattern) {
		this.pattern = pattern;
	}
	public String getValue() {
		return org.apache.commons.lang.StringUtils.defaultString(value);
	}
	public void setValue(String value) {
		this.value = value;
	}
}
