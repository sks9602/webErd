package com.admin.erd.download.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.ModelMap;

import com.myframework.dao.MyFrameworkSqlDao;
import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;
import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseData;

import lombok.extern.slf4j.Slf4j;

@Service("downLoadSvc")
@Slf4j
public class DownLoadSvc {
	@Autowired
	private MyFrameworkSqlDao sqlDao;


	public void entityColumList(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> tables = sqlDao.selectList("mapper.erd.entity.selectErdEntityList", sqlParamMap);
		SqlResultList<SqlResultMap<String, Object>> columns = sqlDao.selectList("mapper.erd.entity.selectEntityColumList", sqlParamMap);
		SqlResultList<SqlResultMap<String, Object>> indexs = sqlDao.selectList("mapper.erd.entity.selectIndexListGroupConcat", sqlParamMap);
	
		myFrameworkResponseData.put("tables", tables);
		myFrameworkResponseData.put("columns", columns);
		myFrameworkResponseData.put("indexs", indexs);
	}
	
	public void downloadWord(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> words = sqlDao.selectList("mapper.erd.word.selectWordList", sqlParamMap);
	
		myFrameworkResponseData.put("words", words);
	}
}
