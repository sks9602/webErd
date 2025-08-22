package com.common.file.controller;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.net.URLEncoder;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

import com.common.bean.EnvBean;
import com.common.file.service.FileSvc;
import com.myframework.vo.MyFrameworkLoginVO;
import com.myframework.was.file.handler.vo.FileProcessVO;
import com.myframework.was.param.RequestParamMap;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class FileController {
	@Resource(name = "fileSvc")
	private FileSvc fileSvc;

	@Autowired
	private EnvBean dainEnvBean;
	
	@RequestMapping(value="/system/file/uploadIndicate.do")
	public ResponseEntity uploadIndicate(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		FileProcessVO fileProcessVO = (FileProcessVO) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY);
	
		return ResponseEntity.ok(fileProcessVO);
	}
	
	@RequestMapping(value="/system/file/uploadComplete.do")
	public ResponseEntity uploadComplete(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		request.getSession().removeAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY);
		
		FileProcessVO fileProcessVO = FileProcessVO.builder().percentage(0).build();
		
		return ResponseEntity.ok(fileProcessVO);
	}
	
	@RequestMapping(value="/system/file/download.do")
	public void fileDownload(ModelMap model, RequestParamMap paramMap, HttpServletRequest request, HttpServletResponse response) {
		
		String fileType = paramMap.get("fileType");
		
		String fileStorePath = dainEnvBean.getFileStorePath();
		
		String filePath = fileStorePath+"template/";
		String fileDownName= "";
		
		if( "word".equals(fileType)) {
			filePath += "Word.xlsx";
			fileDownName= "단어사전.xlsx";
		} else if( "developer".equals(fileType)) {
			filePath += "Developer.xlsx";
			fileDownName= "개발자목록(Sample).xlsx";
		} else if( "menu".equals(fileType)) {
			filePath += "menu.xlsx";
			fileDownName= "메뉴목록(Sample).xlsx";
		} else {
			filePath += "TableLayout.xlsx";
			fileDownName= "테이블레이아웃(Sample).xlsx";
		}
		
		File file = null;
		BufferedInputStream in = null;
		BufferedOutputStream out = null;
		try {
			file = new File(filePath);
			
			int fieSize = (int) file.length();
			
			String encodeFileName = "attachment; filename*=UTF-8" + "''"+ URLEncoder.encode(fileDownName, "UTF-8");
			response.setContentType("application/octet-stream; charset=utf-8");
			response.setHeader("Content-Disposition", encodeFileName);
			response.setContentLengthLong(fieSize);
			
			log.info("{}", file);
			
			in = new BufferedInputStream(new FileInputStream(file));
			out = new BufferedOutputStream(response.getOutputStream());
			
			byte [] buffer = new byte[4096];
			int bytesRead = 0;
			
			while((bytesRead = in.read(buffer))!=-1) {
				out.write(buffer, 0, bytesRead);
			}
			out.flush();
		} catch(Exception e) {
			e.printStackTrace();
		} finally {

			try {
				in.close();
			} catch (IOException e) {
				e.printStackTrace();
			}
			try {
				out.close();
			} catch (IOException e) {
				e.printStackTrace();
			}
		}
	}
}
