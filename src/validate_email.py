import re


LOCAL_PART_PATTERN = re.compile(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+$")
DOMAIN_LABEL_PATTERN = re.compile(r"^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$")


def is_valid_email(address: str) -> bool:
    """Return whether address is a valid common-format email address."""
    if not isinstance(address, str) or address != address.strip():
        return False
    if len(address) > 254 or address.count("@") != 1:
        return False

    local_part, domain = address.rsplit("@", 1)
    if not local_part or len(local_part) > 64:
        return False
    if not LOCAL_PART_PATTERN.fullmatch(local_part):
        return False
    if local_part.startswith(".") or local_part.endswith(".") or ".." in local_part:
        return False

    domain_labels = domain.split(".")
    if len(domain_labels) < 2:
        return False
    if any(not DOMAIN_LABEL_PATTERN.fullmatch(label) for label in domain_labels):
        return False
    if len(domain_labels[-1]) < 2 or not domain_labels[-1].isalpha():
        return False

    return True