import dayjs from 'dayjs';

function getDiff(param: string | Date): string | undefined {
  const evtDate = dayjs(param);

  if (!evtDate.isValid()) return;

  // const now = dayjs();
  // const diffInHours = now.diff(evtDate, 'hours');
  // const diffInDays = Math.floor(diffInHours / 24);
  // const remainingHours = diffInHours - diffInDays * 24;

  // You can uncomment this logic if you want human-friendly time
  // if (diffInDays === 0) {
  //   return `${remainingHours} hour${remainingHours !== 1 ? 's' : ''} ago`;
  // }

  return evtDate.format('MMMM DD, YYYY h:mm A');
}

export { getDiff };
