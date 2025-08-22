package com.admin.erd.memo.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.ModelMap;

import com.myframework.dao.MyFrameworkSqlDao;
import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;
import com.myframework.was.param.RequestParamMap;

import lombok.extern.slf4j.Slf4j;

@Service("memoSvc")
@Slf4j
public class MemoSvc {

	@Autowired
	private MyFrameworkSqlDao sqlDao;
	
	public void dataList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.memo.selectMemoList", sqlParamMap);

		model.addAttribute("dataList", list);
	}
	
}
