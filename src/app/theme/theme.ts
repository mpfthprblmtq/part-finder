import { createTheme } from '@mui/material/styles';

const theme = createTheme({
    typography: {
        fontFamily: '"Open Sans"'
    },
    palette: {
        primary: {
            main: '#4C86A8',
            contrastText: '#ffffff',
        },
        secondary: {
            main: '#D7CEC7',
        },
        success: {
            main: '#108000',
        },
        error: {
            main: '#BD0000',
        },
        text: {
            primary: '#303030',
        },
    },
});

export default theme;