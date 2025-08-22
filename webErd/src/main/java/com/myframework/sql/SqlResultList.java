package com.myframework.sql;

import java.util.ArrayList;
import java.util.Collection;

import lombok.extern.slf4j.Slf4j;

@Slf4j
public class SqlResultList<E> extends ArrayList<E> {

    /**
     * 
     */
    private static final long serialVersionUID = -4284579944844310084L;
    
    
    public SqlResultList(Collection<? extends E> list) {
    	
    	/*	
        for (E row : list) {
        	String [] cols = new String[]{"TABL_SCD_NM", "TABL_SCD_ALL", "ENTITY_UNIQUE_NM" ,"TABL_SCD", "TABL_DESC"};
        	
        	for(String col : cols) {
	            Object data = ((SqlResultMap<String, Object>) row).get(col);
	            
	            if( data != null ) {
	            	log.info( data.getClass().getName() );
	            }
	            
	            
	            if (data instanceof ByteArrayInputStream) {
	                ByteArrayInputStream byteArrayInputStream = (ByteArrayInputStream) data;
	                
	                byte[] byteArray = new byte[byteArrayInputStream.available()];
	                
	                String base64Encoded = Base64.getEncoder().encodeToString(byteArray);
	                ((SqlResultMap<String, Object>) row).put(col, base64Encoded);
	            } else if (data instanceof MariaDbBlob) {
	                Blob blob = (MariaDbBlob) data;
					try {
		                ((SqlResultMap<String, Object>) row).put(col, ClobToString.convertBlobToString(blob));
					} catch (Exception e) {
						e.printStackTrace();
					} 
	            }
        	}
        }
        */
        super.addAll(list);
    }
}
