const DateUtils = {
    diffDays: (d1, d2) => {
        const date1 = new Date(d1);
        const date2 = new Date(d2);
        const diffMs = date2 - date1;
        // return Math.floor(diffMs / (1000 * 60 * 60 * 24));
        return (diffMs / (1000 * 60 * 60 * 24));
    },
    addDays: (date, days) => {
        const result = new Date(date);
        const fullDays = Math.floor(days);
        const halfDay = Math.abs(days % 1) === 0.5;
        result.setDate(result.getDate() + fullDays);
        if (halfDay) {
            result.setHours(12, 0, 0, 0);
        } else {
            result.setHours(0, 0, 0, 0);
        }
        return result;
    },
    max: (d1, d2) => {
        if (d1 > d2) {
            return d1;
        } else if (d2 > d1) {
            return d2;
        } else {
            return d1;
        }
    },
    today : (delemeter) => {
      const date = new Date();
      var mm = date.getMonth() + 1; // getMonth() is zero-based
      var dd = date.getDate();
    
      return [date.getFullYear(),
              (mm>9 ? '' : '0') + mm,
              (dd>9 ? '' : '0') + dd
             ].join(delemeter||'');
    },
    formatDate: (d) => {
        const year = d.getFullYear();
        const month = String(d.getMonth() + 1).padStart(2, '0');
        const day = String(d.getDate()).padStart(2, '0');
        return `${year}-${month}-${day}`;
    },
    isSameDate: (d1, d2) => {
        return d1.getFullYear() === d2.getFullYear() &&
               d1.getMonth() === d2.getMonth() &&
               d1.getDate() === d2.getDate();
    },
    isSameDateTime: (date1, date2) => {
        if (!(date1 instanceof Date) || !(date2 instanceof Date) || isNaN(date1) || isNaN(date2)) {
            return false;
        }
        return date1.getTime() === date2.getTime();
    },
    adjustHalfDay: (dateStr, isHalfDay, type) => {
        const date = new Date(dateStr);
        if (isHalfDay) {
            let addDay = 0;
            if( type === 'START') {
                addDay = 0.5
            } else if(type === 'END') {
                addDay = 0.5
            }
            return DateUtils.addDays(date, addDay);
        }
        date.setHours(0, 0, 0, 0);
        return date;
    },
    isHolidayNotWeekend: (date, _fixedHolidays, tempHolidays) => {
        const dateStr = DateUtils.formatDate(date);
        
        const fixedHolidays = _fixedHolidays.map(item => item.HOLIDAY_YMD);
        return fixedHolidays.includes(dateStr) ||
               tempHolidays.includes(dateStr);
    },
    isHoliday: (date, _fixedHolidays, tempHolidays) => {
        const dateStr = DateUtils.formatDate(date);
        
        const fixedHolidays = _fixedHolidays.filter(item => item.USE_YN === 'Y' && item.ROW_STATUS !== 'inserted').map(item => item.HOLIDAY_YMD);
        return date.getDay() === 0 || date.getDay() === 6 ||
               fixedHolidays.includes(dateStr) ||
               tempHolidays.includes(dateStr);
    },
    calculateWorkingDays: (startDate, endDate, startHalfDay, endHalfDay, fixedHolidays, tempHolidays) => {
        if (!startDate || !endDate) return null;
        let start = new Date(startDate+"T00:00:00");
        let end = DateUtils.addDays(new Date(endDate+"T00:00:00"), 1);
        if (startHalfDay) {
            start = DateUtils.addDays(start, 0.5);
        }
        if (endHalfDay) {
            end = DateUtils.addDays(end, -0.5);
        }
        if (end < start) return 0;
        let count = 0;
        let current = new Date(start);
        current.setHours(0, 0, 0, 0);
        while (current < end) {
            if (!DateUtils.isHoliday(current, fixedHolidays, tempHolidays)) {
                if (DateUtils.isSameDate(current, start) && startHalfDay && DateUtils.isSameDate(current, end) && endHalfDay) {
                    count -= 1;
                } else if (DateUtils.isSameDate(current, start) && startHalfDay) {
                    count += 0.5;
                } else if (DateUtils.isSameDate(current, end) && endHalfDay) {
                    count += 0.5;
                } else {
                    count += 1;
                }
            }
            current.setDate(current.getDate() + 1);
        }
        return count;
    },
    getHours : (date) => {
        return ("0" + date.getHours()).slice(-2);
    }
};