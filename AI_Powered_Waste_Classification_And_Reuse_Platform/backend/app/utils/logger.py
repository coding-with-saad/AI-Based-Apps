import logging
import re

SENSITIVE_PATTERNS = [
    (re.compile(r'("?password"?\s*:\s*)"[^"]+"', re.IGNORECASE), r'\1"***REDACTED***"'),
    (re.compile(r'("?token"?\s*:\s*)"[^"]+"', re.IGNORECASE), r'\1"***REDACTED***"'),
    (re.compile(r'("?secret"?\s*:\s*)"[^"]+"', re.IGNORECASE), r'\1"***REDACTED***"'),
    (re.compile(r'(Bearer\s+)[A-Za-z0-9\-\._~\+\/]+=*', re.IGNORECASE), r'\1***REDACTED_JWT***'),
]

class SensitiveDataRedactorFormatter(logging.Formatter):
    """Custom logging formatter that redacts passwords, tokens, and secrets."""

    def format(self, record):
        original = super().format(record)
        redacted = original
        for pattern, replacement in SENSITIVE_PATTERNS:
            redacted = pattern.sub(replacement, redacted)
        return redacted

def setup_logger():
    logger = logging.getLogger("greenguardian")
    logger.setLevel(logging.INFO)

    if not logger.handlers:
        handler = logging.StreamHandler()
        formatter = SensitiveDataRedactorFormatter(
            '[%(asctime)s] [%(levelname)s] in %(module)s: %(message)s'
        )
        handler.setFormatter(formatter)
        logger.addHandler(handler)

    return logger
