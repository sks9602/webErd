package com.myframework.was.file.handler.vo;

import java.io.Serializable;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

@Setter
@Getter
@Builder
@ToString
public class FileProcessVO  implements Serializable {

	private static final long serialVersionUID = -6755460271407770594L;
			
	private int percentage;
}
