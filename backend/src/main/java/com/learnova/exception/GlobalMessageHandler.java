package com.learnova.exception;

import com.learnova.dto.error.ApiError;
import jakarta.servlet.http.HttpServletRequest;
import java.time.Instant;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalMessageHandler {

    private final MessageSource messageSource;

    public GlobalMessageHandler(MessageSource messageSource) {
        this.messageSource = messageSource;
    }

    @ExceptionHandler(CourseNotFoundException.class)
    public ResponseEntity<ApiError> handleCourseNotFoundException(CourseNotFoundException ex,
            HttpServletRequest request) {

        String message = this.messageSource.getMessage("course.not-found", new Object[]{
                ex.getCourseId()
        }, request.getLocale());

        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(UserNotFoundException.class)
    public ResponseEntity<ApiError> handleUserNotFoundException(UserNotFoundException ex, HttpServletRequest request) {
        String message = messageSource.getMessage("user.not-found", new Object[]{
                ex.getUserId()
        }, request.getLocale());

        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(UserDeletedException.class)
    public ResponseEntity<ApiError> handleUserDeletedException(UserDeletedException ex, HttpServletRequest request) {
        String message = messageSource.getMessage("user.deleted", new Object[]{
                ex.getUserId()
        }, request.getLocale());

        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(UserProfileConflictException.class)
    public ResponseEntity<ApiError> handleUserProfileConflictException(UserProfileConflictException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("user.profile-conflict", new Object[]{
                ex.getConflictingField()
        }, request.getLocale());

        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(LessonNotFoundException.class)
    public ResponseEntity<ApiError> handleLessonNotFoundException(LessonNotFoundException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("lesson.not-found", new Object[]{
                ex.getLessonId()
        }, request.getLocale());

        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(LessonPositionConflictException.class)
    public ResponseEntity<ApiError> handleLessonPositionConflictException(LessonPositionConflictException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("lesson.position-conflict", new Object[]{
                ex.getPosition()
        }, request.getLocale());

        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(KeycloakUserNotFoundException.class)
    public ResponseEntity<ApiError> handleKeycloakUserNotFoundException(KeycloakUserNotFoundException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("user.keycloak-not-found", new Object[]{
                ex.getKeycloakId()
        }, request.getLocale());

        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(RatingNotFoundException.class)
    public ResponseEntity<ApiError> handleRatingNotFoundException(RatingNotFoundException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("rating.not-found", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(RatingConflictException.class)
    public ResponseEntity<ApiError> handleRatingConflictException(RatingConflictException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("rating.conflict", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(EnrollmentNotFoundException.class)
    public ResponseEntity<ApiError> handleEnrollmentNotFoundException(EnrollmentNotFoundException ex,
            HttpServletRequest request) {
        String message;
        if (ex.getEnrollmentId() != null) {
            message = messageSource.getMessage("enrollment.not-found", new Object[]{
                    ex.getEnrollmentId()
            }, ex.getMessage(), request.getLocale());
        } else {
            message = ex.getMessage();
        }
        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(EnrollmentConflictException.class)
    public ResponseEntity<ApiError> handleEnrollmentConflictException(EnrollmentConflictException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("enrollment.conflict", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(CourseConflictException.class)
    public ResponseEntity<ApiError> handleCourseConflictException(CourseConflictException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("course.conflict", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(InvalidEnrollmentStateException.class)
    public ResponseEntity<ApiError> handleInvalidEnrollmentStateException(InvalidEnrollmentStateException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("enrollment.invalid-state", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.BAD_REQUEST, message, request);
    }

    @ExceptionHandler(InvalidCourseStateException.class)
    public ResponseEntity<ApiError> handleInvalidCourseStateException(InvalidCourseStateException ex,
            HttpServletRequest request) {
        String message = messageSource.getMessage("course.invalid-state", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.BAD_REQUEST, message, request);
    }

    @ExceptionHandler(QuizNotFoundException.class)
    public ResponseEntity<ApiError> handleQuizNotFoundException(QuizNotFoundException ex, HttpServletRequest request) {
        String message = this.messageSource.getMessage("quiz.not-found", new Object[]{
                ex.getQuizId()
        }, request.getLocale());
        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(QuestionNotFoundException.class)
    public ResponseEntity<ApiError> handleQuestionNotFoundException(QuestionNotFoundException ex,
            HttpServletRequest request) {
        String message = this.messageSource.getMessage("question.not-found", new Object[]{
                ex.getQuestionId()
        }, request.getLocale());
        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(QuizAttemptNotFoundException.class)
    public ResponseEntity<ApiError> handleQuizAttemptNotFoundException(QuizAttemptNotFoundException ex,
            HttpServletRequest request) {
        String message = this.messageSource.getMessage("quiz-attempt.not-found", new Object[]{
                ex.getAttemptId()
        }, request.getLocale());
        return buildError(HttpStatus.NOT_FOUND, message, request);
    }

    @ExceptionHandler(InvalidQuizStateException.class)
    public ResponseEntity<ApiError> handleInvalidQuizStateException(InvalidQuizStateException ex,
            HttpServletRequest request) {
        String message = this.messageSource.getMessage("quiz.invalid-state", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.BAD_REQUEST, message, request);
    }

    @ExceptionHandler(QuizConflictException.class)
    public ResponseEntity<ApiError> handleQuizConflictException(QuizConflictException ex, HttpServletRequest request) {
        String message = this.messageSource.getMessage("quiz.conflict", new Object[]{
                ex.getReason()
        }, ex.getReason(), request.getLocale());
        return buildError(HttpStatus.CONFLICT, message, request);
    }

    @ExceptionHandler(AttachmentNotFoundException.class)

    public ResponseEntity<ApiError> handleAttachmentNotFoundException(AttachmentNotFoundException ex,
                                                                      HttpServletRequest request) {
        String message = messageSource.getMessage("attachment.not-found", new Object[]{
            ex.getAttachmentId()
        }, request.getLocale());
        return buildError(HttpStatus.NOT_FOUND, ex.getMessage(), request);
    }

    private ResponseEntity<ApiError> buildError(HttpStatus httpStatus, String message, HttpServletRequest request) {
        ApiError error = new ApiError(Instant.now(), httpStatus.value(), httpStatus.getReasonPhrase(), message,
                request.getRequestURI());
        return ResponseEntity.status(httpStatus.value()).body(error);
    }
}
