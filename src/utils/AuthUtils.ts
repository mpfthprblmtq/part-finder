export const determineRedirectURI = (url: string) => {
  if (url.includes('parts.brick-trader.com')) {
    return 'https://parts.brick-trader.com';
  } else {
    return 'http://localhost:5173';
  }
};