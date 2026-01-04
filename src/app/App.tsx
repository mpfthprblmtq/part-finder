import './App.css'
import {ThemeProvider} from "@mui/material";
import {SnackbarProvider} from "./contexts/SnackbarProvider.tsx";
import {Auth0Provider} from "@auth0/auth0-react";
import {FC} from "react";
import {determineRedirectURI} from "../utils/AuthUtils.ts";
import {UserProvider} from "./contexts/UserContext.tsx";
import theme from "./theme/theme.ts";
import Box from "@mui/material/Box";
import {AuthGuard} from "./AuthGuard.tsx";

const App: FC = () => {

    return (
        <ThemeProvider theme={theme}>
            <SnackbarProvider>
                <Auth0Provider
                    domain={import.meta.env.VITE_AUTH0_DOMAIN!}
                    clientId={import.meta.env.VITE_AUTH0_CLIENT_ID!}
                    useRefreshTokens={true}
                    cacheLocation="localstorage"
                    authorizationParams={{
                        redirect_uri: determineRedirectURI(window.location.href),
                    }}>
                    <AuthGuard>
                        <UserProvider>
                            <Box style={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-around' }}>
                                <img src='https://media1.tenor.com/m/Tsob5aHiS3UAAAAC/hello-there.gif'  alt='obi-wan'/>
                            </Box>
                        </UserProvider>
                    </AuthGuard>
                </Auth0Provider>
            </SnackbarProvider>
        </ThemeProvider>
    )
}

export default App;