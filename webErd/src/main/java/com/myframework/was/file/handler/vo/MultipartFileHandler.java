package com.myframework.was.file.handler.vo;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import com.common.bean.EnvBean;
import com.common.login.vo.LoginVo;
import com.myframework.dao.MyFrameworkSqlDao;
import com.myframework.exception.MyFrameworkException;
import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultMap;
import com.myframework.was.param.RequestParamMap;

import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;

@Component
@Slf4j
public class MultipartFileHandler {
	@Autowired
	private EnvBean dainEnvBean;

	@Autowired
	private MyFrameworkSqlDao sqlDao;

	private Map<String, Set<String>> extMap = null;
	
	/**
	 * 
	 * @param req
	 * @param fileParamName 파일 파일미터 명.
	 * @param fimReferKeyId 참고키
	 * @param paramMap
	 * @return
	 * @throws DainException 
	 * @throws Exception
	 */
	public MultipartFileVO getMultipartFileList(HttpServletRequest req, LoginVo loginVo, String fileParamName, String fimReferKeyId, RequestParamMap paramMap ) throws MyFrameworkException {
		MultipartFileVO multipartFileVO = new MultipartFileVO();

		String fileStorePath =  dainEnvBean.getFileStorePath();

		try {

			
			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();

			log.info(" fileStorePath : " + fileStorePath);
			
			List<HashMap<String, Object>> addedFileList = new ArrayList<HashMap<String, Object>>();
			MultipartFile[] mpFiles = (MultipartFile[]) paramMap.getMultipartFile(fileParamName+"_FILE");
				
			// 저장된 물리 파일 삭제여부.
			String pysicalDelete = paramMap.get(fileParamName+"_PYSICAL_DELETE");
	
			String dirNm = new SimpleDateFormat("yyyyMMdd").format(new Date());
	
			log.info(" dirNm : " + dirNm);

			String savePath = null;
	
			File saveFolder = null;
			
			// 파일 파라미터 명을 설정한다.
			multipartFileVO.setName(fileParamName);
	
			log.info(" fileParamName : " + fileParamName);

			// 확장자 유효성 검사.
			String errorMsg = checkFileExtension( req, fileParamName, paramMap, multipartFileVO, mpFiles ) ;
			
			log.info(" errorMsg : " + errorMsg);
			
			// 확장자 유효성 검사 오류메시지 있을 경우 = 확장자가 유효하지 않을 경우.
			if( StringUtils.isNotEmpty(errorMsg) ) {
				multipartFileVO.setSuccess(false);
				multipartFileVO.setErrorMessage(errorMsg);
			}
				
			// 첨부파일  새번호 채번.
			SqlResultMap<String, Object> detail = sqlDao.select("com.dao.system.file.selectFileIdNext", sqlParamMap);
			multipartFileVO.setFileUid(detail.getString("FILE_UID"));

			// 새로 채번한 file PK를 등록.
			paramMap.put("FILE_UID", multipartFileVO.getFileUid());

			if( mpFiles !=null ) {
				// 첨부파일 master merge
				log.info("paramMap.getMap() = " + paramMap.getMap());
				
				// 파라미터 설정.
				sqlParamMap.putAll(paramMap.getMap());
				sqlParamMap.put("FILE_CATEGORY", getParam(paramMap, fileParamName, "FILE_CATEGORY") );
				sqlParamMap.put("SECTION_NM", getParam(paramMap, fileParamName, "SECTION_NM"));
				
				int resultMerge = sqlDao.insert("com.dao.system.file.insertCmnFile", sqlParamMap);
			}

			List<HashMap<String, Object>> fileList = new ArrayList<HashMap<String, Object>>();
			
			if( mpFiles !=null ) {
				HashMap<String, Object> fileMap = null;
				// 추가된 파일 번호.

				for( int i=0; i<mpFiles.length ;i++ ) {
					MultipartFile mpFile = mpFiles[i];
	
					fileMap = new HashMap<String, Object>();
	
					// 파일 순번 등록
					fileMap.put("SEQ", i+1);

					// 확장자 명
					String extName = "";
	
					if( mpFile.getOriginalFilename().indexOf(".")>0) {
						extName = mpFile.getOriginalFilename().substring(mpFile.getOriginalFilename().lastIndexOf(".")+1);
					}

					
					// 새로 생성될 파일명 : 시분_UUID()
					String newFileName = new SimpleDateFormat("HHmmssSSS").format(new Date()) +"_"+ String.valueOf(Double.valueOf((Math.random()*100000)).longValue()) + "."+ extName;
	
					
					// 원본 파일 명
					fileMap.put("ORI_FILE_NM", mpFile.getOriginalFilename());
					// 파일 크기
					fileMap.put("FILE_SIZE", String.valueOf(mpFile.getSize()));
					// 확장자 명
					fileMap.put("FILE_EXT", extName);
					
					
					// 저장 경로.
					savePath = fileStorePath + getParam(paramMap, fileParamName, "FILE_CATEGORY")  + "/" + dirNm;
	
					// 동영상 or 일반 파일 디렉토리 생성
					saveFolder = new File(savePath);
					// 저장 경로
					fileMap.put("FILE_PATH", savePath);
	
					log.info( " savePath : " + savePath);
					
					// 저장 경로 생성.
					if (!saveFolder.exists() || saveFolder.isFile()) {
						boolean mkdir = saveFolder.mkdirs();
						
						log.info( " mkdir : " + mkdir);
					}
					
					try {
						File uploadedFile = new File(saveFolder.getPath()+"/"+newFileName);
	
						mpFile.transferTo(uploadedFile);

						fileMap.put("SAVED_FILE_NM", newFileName);

					} catch (IllegalStateException | IOException e) {
						log.error("multipleFileUpload e.toString() = " + e.toString());
	
						return null;
					}
					// 파일 정보 저장.
					addedFileList.add(fileMap);
				}
				
				multipartFileVO.setAddedFileList(addedFileList);
				
				// 첨부파일이 있을 경우  db저장.
				if( addedFileList!=null && addedFileList.size()>0) {
	
					// 파일 저장 처리.
					for( HashMap<String, Object> addFileInfo : addedFileList) {
						
						SqlParamMap<String, Object> insSqlParamMap = new SqlParamMap<String, Object>();
						
						insSqlParamMap.putAll(addFileInfo);
	
						insSqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
						insSqlParamMap.put("FILE_UID", multipartFileVO.getFileUid());
						insSqlParamMap.put("DEL_YN", "N");
						insSqlParamMap.put("SESSION_USR_UID", loginVo.getUsrUid());
	
						int result = sqlDao.insert("com.dao.system.file.insertFileDtl", insSqlParamMap);
					}
				}
			}
			
			
			// 성공 처리.
			multipartFileVO.setSuccess(true);
	
			//파일 등록 결과를 HttpServletRequest에 저장한다.
			setFileResultListToHttpRequest(req, multipartFileVO);
		} catch( RuntimeException e) {
			e.printStackTrace();
			throw new MyFrameworkException(e.getMessage());
		}
		
		return multipartFileVO;
	}
	
	
	public String getParam(RequestParamMap paramMap, String fileParamName, String paramName) {
		return paramMap.get(fileParamName+"_"+ paramName);
	}
	
	public String [] getParamValues(RequestParamMap paramMap, String fileParamName, String paramName) {
		return paramMap.getValues(fileParamName+"_"+ paramName);
	}
	
	/**
	 * 확장자 유효성 검사 결과
	 * 
	 * @param req
	 * @param fileParamName
	 * @param paramMap
	 * @param multipartFileVO
	 * @param mpFiles
	 * @return - null : 확장자 유효성 검사 장상, not null : 확장자 오류
	 */
	public String checkFileExtension(HttpServletRequest req, String fileParamName, RequestParamMap paramMap, MultipartFileVO multipartFileVO, MultipartFile[] mpFiles ) {
		// 확장자 유형 명.
		String extType = paramMap.get(fileParamName+"_type");

		
		log.info(" extType : " + extType );

		
		String errorMessage = null;
		// 확장자 유형 파라미터 없을 경우 오류.
		if( StringUtils.isEmpty(extType)) {
			errorMessage = "업로드 가능한 확장자 유형이 설정되지 않았습니다.";
			
			//파일 등록 결과를 HttpServletRequest에 저장한다.
			setFileResultListToHttpRequest(req, multipartFileVO);
			
			return errorMessage;
		}
		// 확장자 검사 
		Set<String> extSet = null;
		
		if( "office".equals(extType) ) {
			extSet = new HashSet<String>(dainEnvBean.getExtListOffice());
		} else if( "zip".equals(extType) ) {
			extSet = new HashSet<String>(dainEnvBean.getExtListZip());
		} else if( "img".equals(extType) ) {
			extSet = new HashSet<String>(dainEnvBean.getExtListImg());
		} else if( "excel".equals(extType) ) {
			extSet = new HashSet<String>(dainEnvBean.getExtListExcel());
		} 
		
		log.info(" extType : " + extType);
		log.info(" extSet : " + extSet);

		
		// 확장자 Set 없을 경우..
		if( extSet == null ) {
			errorMessage = "업로드 가능한 확장자 유형이 설정되지 않았습니다.";
			
			//파일 등록 결과를 HttpServletRequest에 저장한다.
			setFileResultListToHttpRequest(req, multipartFileVO);

			return errorMessage;
		}

		if( mpFiles !=null ) {
			for( int i=0; i<mpFiles.length ;i++ ) {
				MultipartFile mpFile = mpFiles[i];
				
				// 확장자 명
				String extName = "";

				if( mpFile.getOriginalFilename().indexOf(".")>0) {
					extName = mpFile.getOriginalFilename().substring(mpFile.getOriginalFilename().lastIndexOf(".")+1);
				}
				
				if( !extSet.contains(extName.toLowerCase())) {
					errorMessage = "첨부파일은 ["+ extSet.toString().replaceAll("[\\[\\]]", "") +"] 확장자를 가진 파일만 업로드 가능합니다.";
					
					//파일 등록 결과를 HttpServletRequest에 저장한다.
					setFileResultListToHttpRequest(req, multipartFileVO);
					
					return errorMessage;
				}
			}
		}
		return errorMessage;
	}
	/**
	 * 파일 등록 결과를 HttpServletRequest에 저장한다.
	 * @param req
	 * @param multipartFileVO
	 */
	private void setFileResultListToHttpRequest(HttpServletRequest req, MultipartFileVO multipartFileVO) {
		List<MultipartFileVO> resultList = (List<MultipartFileVO>) req.getAttribute("fileResultList");

		// 이전 담긴 파일 정보가 없을 경우. 객체 생성.
		if( resultList == null ) {
			resultList = new ArrayList<MultipartFileVO>();
		}	
		
		// 오류가 한번이라도 있으면 .. 오류 처리..
		if( multipartFileVO.isSuccess() == false) {
			req.setAttribute("fileResultOfAll", false);	
		} else {
			Boolean fileResultOfAll = (Boolean) req.getAttribute("fileResultOfAll");
			// 정상이더라도, 이전에 등록된 값이 없을 경우에만 성공 처리.
			if( fileResultOfAll == null ) {
				req.setAttribute("fileResultOfAll", true);	
			}
		}

		
		// Request Scope에 담기.
		resultList.add(multipartFileVO);			
		req.setAttribute("fileResultList", resultList);		
	}


	public Map<String, Set<String>> getExtMap() {
		return extMap;
	}

	public void setExtMap(Map<String, Set<String>> extMap) {
		this.extMap = extMap;
	}

}
