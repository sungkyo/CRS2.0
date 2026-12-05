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
 * 파일명 : FcTag.java
 * 작성날짜 : 2016. 6. 20.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class CheckboxTag extends RequestContextAwareTag {
	private static final long serialVersionUID = -6109240388618621120L;

	@Autowired
	private CommonService commonService;
	
	private String upperCd = "";
	private String id = "";
	private String name = "";
	private String cssClass = "";
	private String style = "";
	private String value = "";
	private String text = "";
	private String labelClass = "";
	private String checked = "";
	private String checkedValue = "";
	private String disabled = "";
	
	@Override
	protected int doStartTagInternal() throws Exception {
		if (commonService == null) {
			WebApplicationContext wac = getRequestContext().getWebApplicationContext();
			AutowireCapableBeanFactory beanFactory = wac.getAutowireCapableBeanFactory();
			
			beanFactory.autowireBean(this);
		}

		List<CommonVO> list = null;
		
		StringBuilder content = new StringBuilder();
		
		try {
			CommonVO vo = new CommonVO();
			vo.setUpperCd(upperCd);
			list = commonService.selectComCodeList(vo);
		} catch (Exception e) {
			e.printStackTrace();
			list = new ArrayList<CommonVO>();
		}
		
		for (int i=0; i<list.size(); i++) {
			CommonVO vo = list.get(i);
			if (value != null && value.equals(vo.getCode()) == true) {
				String checkedText = "";
				if ("Y".equals(checked) == true) {
					checkedText = "checked";
				}
				if (value != null && value.equals(checkedValue)) {
					checkedText = "checked";
				}
				
				String strDisabled = "";
				if ("Y".equalsIgnoreCase(disabled) || "true".equalsIgnoreCase(disabled) || "disabled".equalsIgnoreCase(disabled) || "1".equals(disabled)) strDisabled = "disabled=\"disabled\""; 
				content.append(String.format("<input type=\"checkbox\" id=\"%s\" name=\"%s\" class=\"%s\" style=\"%s\" value=\"%s\" %s %s />", id, name, cssClass, style,  vo.getCode(), checkedText, strDisabled));
				content.append(String.format("<label for=\"%s\" class=\"%s\">%s</label>", id, labelClass, vo.getCdName()));
				if (text != null && text.equals("") == false) {
					content.append(String.format("<label for=\"%s\" class=\"%s\">\"%s\"</label>", id, labelClass, text));
				}
				break;
			}
		}
		pageContext.getOut().write(content.toString());

		return SKIP_BODY;
	}

	public String getId() {
		return id;
	}

	public void setId(String id) {
		this.id = id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getCssClass() {
		return cssClass;
	}

	public void setCssClass(String cssClass) {
		this.cssClass = cssClass;
	}

	public String getStyle() {
		return style;
	}

	public void setStyle(String style) {
		this.style = style;
	}

	public String getValue() {
		return value;
	}

	public void setValue(String value) {
		this.value = value;
	}

	public String getUpperCd() {
		return upperCd;
	}

	public void setUpperCd(String upperCd) {
		this.upperCd = upperCd;
	}

	public String getText() {
		return text;
	}

	public void setText(String text) {
		this.text = text;
	}

	public String getLabelClass() {
		return labelClass;
	}

	public void setLabelClass(String labelClass) {
		this.labelClass = labelClass;
	}

	public String getChecked() {
		return checked;
	}

	public void setChecked(String checked) {
		this.checked = checked;
	}

	public String getDisabled() {
		return disabled;
	}

	public void setDisabled(String disabled) {
		this.disabled = disabled;
	}

	public String getCheckedValue() {
		return checkedValue;
	}

	public void setCheckedValue(String checkedValue) {
		this.checkedValue = checkedValue;
	}
}
