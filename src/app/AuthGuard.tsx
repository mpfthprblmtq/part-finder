import {FC, useEffect} from "react";
import {useAuth0} from "@auth0/auth0-react";
import LoadingSpinner from "../components/_shared/LoadingSpinner.tsx";
import _noop from "lodash/noop";

export const AuthGuard: FC<{ children: React.ReactNode }> = ({ children }) => {
    const { isAuthenticated, isLoading, loginWithRedirect } = useAuth0();

    useEffect(() => {
        if (!isLoading && !isAuthenticated) {
            loginWithRedirect().then(_noop);
        }
    }, [isAuthenticated, isLoading, loginWithRedirect]);

    if (isLoading || !isAuthenticated) return <LoadingSpinner />;
    return <>{children}</>;
};
