import io
import os
import sys

os.environ["AWS_DEFAULT_REGION"] = "eu-north-1"
sys.path.insert(0, "lambda")

import lambda_function


class FakeBody:
    def __init__(self, text):
        self.text = text

    def iter_lines(self):
        return iter(io.BytesIO(self.text.encode()).read().splitlines())


class FakeS3:
    def __init__(self, text):
        self.text = text

    def get_object(self, Bucket, Key):
        return {"Body": FakeBody(self.text)}


def test_wrong_file_name():
    result = lambda_function.check_file("bucket", "landing/merchants/merchants_test.csv")
    assert result == "invalid_file_name"


def test_valid_file():
    lambda_function.s3 = FakeS3("merchant_id,merchant_name,category,country\n")
    result = lambda_function.check_file("bucket", "landing/merchants/merchants_2026-11-01.csv")
    assert result == "valid"


def test_wrong_header():
    lambda_function.s3 = FakeS3("id,name\n")
    result = lambda_function.check_file("bucket", "landing/merchants/merchants_2026-11-01.csv")
    assert result == "invalid_header"
