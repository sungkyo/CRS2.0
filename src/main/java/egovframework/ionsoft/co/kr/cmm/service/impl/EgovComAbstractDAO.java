package egovframework.ionsoft.co.kr.cmm.service.impl;

import java.util.List;
import javax.annotation.Resource;
import com.ibatis.sqlmap.client.SqlMapClient;
import egovframework.rte.psl.dataaccess.EgovAbstractDAO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.service.impl
 * 파일명 : EgovComAbstractDAO.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public abstract class EgovComAbstractDAO extends EgovAbstractDAO {

	/* (non-Javadoc)
	 * @see egovframework.rte.psl.dataaccess.EgovAbstractDAO#setSuperSqlMapClient(com.ibatis.sqlmap.client.SqlMapClient)
	 */
	@Resource(name="egov.sqlMapClient")
	public void setSuperSqlMapClient(SqlMapClient sqlMapClient) {
        super.setSuperSqlMapClient(sqlMapClient);
    }
	
	/* (non-Javadoc)
	 * @see egovframework.rte.psl.dataaccess.EgovAbstractDAO#selectByPk(java.lang.String, java.lang.Object)
	 */
	@Override
    public Object selectByPk(String queryId, Object parameterObject) {
		List list = getSqlMapClientTemplate().queryForList(queryId, parameterObject);
		
		if(list == null || list.size() <= 0){
			return null;
		}
		
		return list.get(0);
    }
}
