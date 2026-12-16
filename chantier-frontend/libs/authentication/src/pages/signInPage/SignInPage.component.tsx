import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Button, PasswordInput, Stack, TextInput, Title } from "@mantine/core";
import { useDisclosure } from "@mantine/hooks";
import { IconAlertOctagon } from "@tabler/icons-react";
import { useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useAuthLoginMutation } from "@chantier-frontend/api-core";
import { LanguageSwitcher } from "@chantier-frontend/i18n";
import { useFieldError } from "@chantier-frontend/user-interface";

import { signInSchema, type SignInFormValues } from "../../types/signIn.zod";

import "./signInPage.style.scss";

// Graduations du mètre ruban (décor) : assez pour couvrir un très grand écran ; le surplus est coupé.
const TAPE_MARKS = Array.from({ length: 60 }, (_, index) => index * 10);

/**
 * Connexion. Choix de la langue avant de se connecter (CA-001.8), mot de passe masquable (CA-001.9),
 * bouton inactif pendant l'envoi (CA-001.6) et un seul message d'échec, quel que soit le motif (CA-001.3).
 * Une fois la session ouverte, `AuthGuard access="anonymous"` renvoie l'utilisateur là d'où il venait.
 */
const SignInPageComponent = () => {
  const { t } = useTranslation("auth");
  const fieldError = useFieldError();
  const { getMessage, getReference } = useApiErrorMessage();
  const [passwordVisible, { toggle: togglePasswordVisibility }] = useDisclosure(false);
  const [login, { isLoading, error }] = useAuthLoginMutation();

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<SignInFormValues>({
    resolver: zodResolver(signInSchema),
    defaultValues: { userName: "", password: "" },
  });

  const onSubmit = async ({ userName, password }: SignInFormValues) => {
    try {
      await login({ loginRequest: { userName, password, isAppMobile: false } }).unwrap();
    } catch {
      // L'erreur est lue depuis l'état de la mutation et affichée ci-dessous.
    }
  };

  return (
    <main className="sign-in">
      <title>{t("signIn.title")}</title>

      <div className="sign-in__brand">
        <div className="sign-in__identity">
          <span className="sign-in__mark">
            {/* Grand écran : le logo complet ; sinon l'emblème, à côté du nom. */}
            <picture>
              <source media="(min-width: 62em)" srcSet="/logo-full-512.png" />
              <img src="/logo-256.png" alt="" />
            </picture>
          </span>
          <p className="sign-in__name">{t("app.title", { ns: "common" })}</p>
        </div>
        <p className="sign-in__motto">{t("signIn.motto")}</p>
      </div>

      <div className="sign-in__tape" aria-hidden="true">
        {TAPE_MARKS.map((mark) => (
          <span key={mark}>{mark}</span>
        ))}
      </div>

      <div className="sign-in__panel">
        <div className="sign-in__language">
          <LanguageSwitcher />
        </div>

        <Stack gap="md" className="sign-in__form">
          <Title order={1} size="h2">
            {t("signIn.title")}
          </Title>

          {error ? (
            <Alert color="red" variant="light" icon={<IconAlertOctagon aria-hidden />} role="alert">
              {getMessage(error)}
              {getReference(error) ? ` ${getReference(error)}` : null}
            </Alert>
          ) : null}

          <form onSubmit={(event) => void handleSubmit(onSubmit)(event)} noValidate>
            <Stack gap="md">
              <TextInput
                size="lg"
                label={t("signIn.username")}
                autoComplete="username"
                autoCapitalize="none"
                spellCheck={false}
                error={fieldError(errors.userName)}
                {...register("userName")}
              />
              <PasswordInput
                size="lg"
                label={t("signIn.password")}
                autoComplete="current-password"
                visible={passwordVisible}
                onVisibilityChange={togglePasswordVisibility}
                visibilityToggleButtonProps={{
                  "aria-label": passwordVisible ? t("signIn.hidePassword") : t("signIn.showPassword"),
                }}
                error={fieldError(errors.password)}
                {...register("password")}
              />
              <Button type="submit" size="lg" mt="xs" fullWidth loading={isLoading}>
                {isLoading ? t("signIn.submitting") : t("signIn.submit")}
              </Button>
            </Stack>
          </form>
        </Stack>
      </div>
    </main>
  );
};

export default SignInPageComponent;
