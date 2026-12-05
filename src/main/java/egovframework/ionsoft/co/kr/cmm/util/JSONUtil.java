/**
 * File Name   : JSONUtil.java
 * Description : 
 * 
 *---------------------------------------------------------------------------
 * Copyright (c) 2016 by DATAMATION co.
 * All rights reserved.
 *---------------------------------------------------------------------------
 * DATE                  AUTHOR               DESCRIPTION
 *---------------------------------------------------------------------------
 * 2016. 4. 26.          hcwon                   Initialize 
 * 2016. 6. 16.          y.kim                   toPagingObject 추가 
 */

package egovframework.ionsoft.co.kr.cmm.util;

import java.io.IOException;
import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.log4j.Logger;
import org.json.simple.JSONArray;
import org.json.simple.JSONObject;

import egovframework.ionsoft.co.kr.core.EgovBaseVO;

/**
 * 
 * 
 * @author   : hcwon
 * @version  : 1.0 
 */

public class JSONUtil {

	/** 로거 */
	private static Logger logger = Logger.getLogger(JSONUtil.class);
	
	/**
	 * 맵형태를 JSONObject 형태로 리턴한다.
	 * @param map
	 * @return
	 */
	public static JSONObject getMapToJSONObject(Map map) {
		
		JSONObject json = null;
		if(map != null){
			json = new JSONObject();
			json.putAll(map);
		}
		return json;
	}
	
	/**
	 * List를 JSONObject 형태로 리턴한다.
	 * @return JSONObject
	 * @throws IOException 테스트기준일 설정 파일을 읽지 못한 경우 예외가 발생한다.
	 */
	public static JSONObject getListToJSONObject(List<?> list) {
		
		JSONObject resultMap = new JSONObject();
		JSONArray jsonArray = new JSONArray();
		JSONObject jsonObj 	= null;
		Object value		= null;
		
		try{
			for(Object entity: list){
				
				jsonObj = new JSONObject();
				
				for (Field field : entity.getClass().getDeclaredFields()){
					
					field.setAccessible(true);
		            value = field.get(entity);
		            
					jsonObj.put(field.getName(), value);
		        }
				
				jsonArray.add(jsonObj);
				jsonObj = null;
			}			resultMap.put("list", jsonArray);
		}catch(Exception e){
			
		}
		
		return resultMap;
	}
	
	/**
	 * DB 조회결과에서 페이징 정보 조회해서 리스트 생성
	 * @param 
	 * @return JSONObject
	 */
	public static JSONObject toPagingObject(List list) {
		
		Map gridData = new HashMap();
		
		if(list == null){
			list = new ArrayList<Object>();
		}
		gridData.put("list", list);
		
		Map page0 = new HashMap();
		
		if (list.size() > 0) {
			
			if(list.get(0) instanceof DMap){
				DMap dmap = (DMap) list.get(0);
				page0.put("pageSize", dmap.getInt("scale", 20));
				page0.put("page", dmap.getInt("page_no", 1));
				page0.put("pageCount", dmap.getInt("total_page", 0));
				page0.put("listCount", dmap.getInt("total_cnt", 0));
				
			}else{
				
				EgovBaseVO vo = (EgovBaseVO)list.get(0);
				page0.put("pageSize", vo.getScale());
				page0.put("page", vo.getPageNo());
				page0.put("pageCount", vo.getTotalPage());
				page0.put("listCount", vo.getTotalCnt());
			}
			
		} else {
			//데이타가 없는경우
			page0.put("pageSize", 20);
			page0.put("page", 0);
			page0.put("pageCount", 0);
			page0.put("listCount", 0);
		}
		gridData.put("page", page0);
		
		JSONObject json = new JSONObject();
		json.putAll(gridData);
		return json;
	}
}
