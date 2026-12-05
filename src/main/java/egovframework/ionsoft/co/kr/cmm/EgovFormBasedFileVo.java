package egovframework.ionsoft.co.kr.cmm;

import java.io.Serializable;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : EgovFormBasedFileVo.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 : Form-based File Upload VO
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
@SuppressWarnings("serial")
public class EgovFormBasedFileVo implements Serializable {
    /** 파일명 */
    private String fileName = "";
    /** ContextType */
    private String contentType = "";
    
    /**최상위파일 경로*/
    private String physicalPath = "";
    
    /** 하위 디렉토리 지정 */
    private String serverSubPath = "";
    
    /** 물리적 파일명 */
    private String physicalName = "";
    
    /** 파일 사이즈 */
    private long size = 0L;
    
    /** 파일 확장자 */
    private String fileExt = "";
    
    /** input 박스 이름 */
    private String inputName = "";
    
    /**web에서의 subpath*/
    private String webSubPath = "";
    
    /**코드로 치환된 classpath*/
    private String classPath = "";
    
    
    public String getPhysicalPath() {
		return physicalPath;
	}

	public void setPhysicalPath(String physicalPath) {
		this.physicalPath = physicalPath;
	}

	public String getInputName() {
		return inputName;
	}
    
	public void setInputName(String inputName) {
		this.inputName = inputName;
	}
	
	/**
     * fileName attribute를 리턴한다.
     * @return the fileName
     */
    public String getFileName() {
        return fileName;
    }
    /**
     * fileName attribute 값을 설정한다.
     * @param fileName the fileName to set
     */
    public void setFileName(String fileName) {
        this.fileName = fileName;
    }
    /**
     * contentType attribute를 리턴한다.
     * @return the contentType
     */
    public String getContentType() {
        return contentType;
    }
    /**
     * contentType attribute 값을 설정한다.
     * @param contentType the contentType to set
     */
    public void setContentType(String contentType) {
        this.contentType = contentType;
    }
    /**
     * serverSubPath attribute를 리턴한다.
     * @return the serverSubPath
     */
    public String getServerSubPath() {
        return serverSubPath;
    }
    /**
     * serverSubPath attribute 값을 설정한다.
     * @param serverSubPath the serverSubPath to set
     */
    public void setServerSubPath(String serverSubPath) {
        this.serverSubPath = serverSubPath;
    }
    /**
     * physicalName attribute를 리턴한다.
     * @return the physicalName
     */
    public String getPhysicalName() {
        return physicalName;
    }
    /**
     * physicalName attribute 값을 설정한다.
     * @param physicalName the physicalName to set
     */
    public void setPhysicalName(String physicalName) {
        this.physicalName = physicalName;
    }
    /**
     * size attribute를 리턴한다.
     * @return the size
     */
    public long getSize() {
        return size;
    }
    
    /**
     * size attribute 값을 설정한다.
     * @param size the size to set
     */
    public void setSize(long size) {
        this.size = size;
    }
	public String getFileExt() {
		return fileExt;
	}
	public void setFileExt(String fileExt) {
		this.fileExt = fileExt;
	}
	
	public String getWebSubPath() {
		return webSubPath;
	}

	public void setWebSubPath(String webSubPath) {
		this.webSubPath = webSubPath;
	}

	public String getClassPath() {
		return classPath;
	}

	public void setClassPath(String classPath) {
		this.classPath = classPath;
	}

	@Override
	public String toString() {
		return "EgovFormBasedFileVo [fileName=" + fileName + ", contentType="
				+ contentType + ", physicalPath=" + physicalPath
				+ ", serverSubPath=" + serverSubPath + ", physicalName="
				+ physicalName + ", size=" + size + ", fileExt=" + fileExt
				+ ", inputName=" + inputName + ", webSubPath=" + webSubPath
				+ ", classPath=" + classPath + "]";
	}
	
	
}
