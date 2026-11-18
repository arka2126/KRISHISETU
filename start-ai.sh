#!/bin/bash
set -e
cd "$(dirname "$0")/ai-service"
exec ./start.sh
