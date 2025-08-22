package com.myframework.dao;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;

@Service
public class _LogService {

	@Autowired
	private MyFrameworkSqlDao sqlDao;
	
    public SqlResultList<SqlResultMap<String, Object>> getAllLogs() {
        return sqlDao.selectList("mapper.log.getAllLogs", new SqlParamMap<String, Object>());
    }

    public void saveLog(String level, String message) {
    	SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
    	sqlParamMap.put("level", sqlParamMap);
    	sqlParamMap.put("message", message);   	
    	sqlDao.insert("mapper.log.insertLog", sqlParamMap);
    }
}
