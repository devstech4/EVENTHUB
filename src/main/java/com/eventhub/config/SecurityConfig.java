
package com.eventhub.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

import com.eventhub.service.CustomUserDetailsService;

import jakarta.servlet.DispatcherType;

@Configuration
public class SecurityConfig {

    private final CustomUserDetailsService userDetailsService;

    public SecurityConfig(CustomUserDetailsService userDetailsService) {
        this.userDetailsService = userDetailsService;
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public DaoAuthenticationProvider authenticationProvider() {
        DaoAuthenticationProvider provider =
                new DaoAuthenticationProvider(userDetailsService);

        provider.setPasswordEncoder(passwordEncoder());

        return provider;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http) throws Exception {

        http
            .authenticationProvider(authenticationProvider())

            .authorizeHttpRequests(auth -> auth

                
                .dispatcherTypeMatchers(
                    DispatcherType.FORWARD,
                    DispatcherType.ERROR,
                    DispatcherType.INCLUDE
                ).permitAll()

                
                .requestMatchers(
                    "/css/**",
                    "/js/**",
                    "/images/**",
                    "/uploads/**",
                    "/webjars/**"
                ).permitAll()

                
                .requestMatchers(
                    "/",
                    "/login",
                    "/register",
                    "/organization/register",
                    "/error",
                    "/access-denied"
                ).permitAll()

                
                .requestMatchers(
                    "/event/**",
                    "/events/*/registration-form",
                    "/events/*/register-custom",
                    "/registration-success/**",
                    "/guest/**"
                ).permitAll()

                
                .requestMatchers(
                    "/events/*/register",
                    "/attendee/**"
                ).hasRole("ATTENDEE")

                
                .requestMatchers("/organization/**")
                    .hasRole("ORGANIZER")

                
                .requestMatchers("/admin/**")
                    .hasRole("ADMIN")

                
                .requestMatchers("/dashboard")
                    .authenticated()

                
                .requestMatchers(
                    "/events",
                    "/events/*",
                    "/events/page/**"
                ).permitAll()

                
                .anyRequest().authenticated()
            )

            .formLogin(form -> form
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .usernameParameter("email")
                .passwordParameter("password")
                .defaultSuccessUrl("/dashboard", true)
                .failureUrl("/login?error=true")
                .permitAll()
            )

            .logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
            )

            .exceptionHandling(exception -> exception
                .accessDeniedPage("/access-denied")
            );

        return http.build();
    }
}
