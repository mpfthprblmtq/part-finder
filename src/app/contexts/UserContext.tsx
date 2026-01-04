import { createContext, FC, ReactElement, useContext, useEffect, useState } from "react";
import { useAuth0 } from "@auth0/auth0-react";
import type {User, UserPreferences} from "../../model/auth/User.ts";
import LoadingSpinner from "../../components/_shared/LoadingSpinner.tsx";
// import {generateHeaders} from "../../utils/ApiUtils.ts";
// import axios from "axios";

interface UserContextType {
    user: User;
    handleUpdateUserPreferences: (userPreferences: UserPreferences) => void;
}

interface UserProviderProps {
    children: ReactElement;
}

const UserContext = createContext<UserContextType | undefined>(undefined);

export const UserProvider: FC<UserProviderProps> = ({ children }) => {
    const [user, setUser] = useState<User | null>(null);
    const { getAccessTokenSilently, isAuthenticated, user: auth0User, isLoading } = useAuth0();

    useEffect(() => {
        if (isLoading) return;
        if (!isAuthenticated) return;
        if (!auth0User) return;

        (async () => {
            try {
                const token = await getAccessTokenSilently();
                setUser({
                    username: auth0User.username ?? "",
                    email: auth0User.email ?? "",
                    userId: auth0User.sub ?? "",
                    userPreferences: {},
                    token,
                });
            } catch (e) {
                console.error("Error fetching user:", e);
            }
        })();
    }, [isAuthenticated, isLoading, auth0User, getAccessTokenSilently]);


    const handleUpdateUserPreferences = (userPreferences: UserPreferences) => {
        setUser({...user, userPreferences: userPreferences} as User);
    }

    if (isLoading || !user || !isAuthenticated || !user.userPreferences) {
        return <LoadingSpinner />;
    } else {
        return (
            <UserContext.Provider value={{ user, handleUpdateUserPreferences }}>
                {children}
            </UserContext.Provider>
        );
    }
};

export const useUser = (): UserContextType => {
    const context = useContext(UserContext);
    if (!context) {
        throw new Error("useUser must be used within a UserProvider");
    }
    return context;
};
