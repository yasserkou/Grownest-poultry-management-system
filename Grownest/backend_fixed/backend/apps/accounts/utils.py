"""
Standardised API response helpers.

All endpoints return:
  Success:  { "success": true,  "data": ... }
  Error:    { "success": false, "message": "...", "errors": {...} }
"""
from rest_framework.response import Response
from rest_framework import status as drf_status


def success_response(data=None, status=drf_status.HTTP_200_OK):
    return Response({"success": True, "data": data}, status=status)


def created_response(data=None):
    return success_response(data, status=drf_status.HTTP_201_CREATED)


def error_response(errors=None, message="Validation error.", status=drf_status.HTTP_400_BAD_REQUEST):
    payload = {"success": False, "message": message}
    if errors:
        payload["errors"] = errors
    return Response(payload, status=status)


def not_found_response(message="Not found."):
    return error_response(message=message, status=drf_status.HTTP_404_NOT_FOUND)


def forbidden_response(message="Permission denied."):
    return error_response(message=message, status=drf_status.HTTP_403_FORBIDDEN)
