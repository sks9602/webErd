package com.myframework.dao;

import java.sql.Timestamp;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

@Setter
@Getter
@NoArgsConstructor
@ToString
public class _LogVo {

    private Long id; // id 컬럼
    private String level; // level 컬럼
    private String message; // message 컬럼
    private Timestamp timestamp; // timestamp 컬럼
}
