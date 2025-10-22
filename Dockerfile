# Custom Odoo 19.0 image with additional Python dependencies
FROM odoo:19.0

# Switch to root to install dependencies
USER root

# Copy requirements file
COPY requirements.txt /tmp/requirements.txt

# Install Python dependencies
RUN pip3 install --break-system-packages --no-cache-dir -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt

# Switch back to odoo user
USER odoo
