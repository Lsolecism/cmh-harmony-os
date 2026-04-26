export  function getDateString(date: Date): string {
  const year = date.getFullYear();
  const month = (date.getMonth() + 1).toString().padStart(2, '0');
  const day = date.getDate().toString().padStart(2, '0');
  const hours = date.getHours().toString().padStart(2, '0');
  const minutes = date.getMinutes().toString().padStart(2, '0');
  const seconds = date.getSeconds().toString().padStart(2, '0');

  // 修改为 ISO 8601 格式（日期和时间之间用 T 连接）
  return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
}



// Wed Jun 25 2025 11:25:00 GMT+0800