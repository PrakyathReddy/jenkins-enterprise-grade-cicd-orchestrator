#!/bin/bash

# SSH into EC2 instance and execute backup commands
ssh -i /Users/prakyathreddy/Desktop/aws-key-for-ec2-us-east1.pem ubuntu@3.81.23.228 << 'EOF'

# Assign jenkins home directory to a variable inside the ec2 instance
JENKINS_HOME="/var/lib/jenkins" 
# jenkins home dir can be identified by going to manage jenkins -> system information -> jenkins home

# Define backup file name with timestamp
BACKUP_NAME="jenkins_backup_$(date +'%Y%m%d_%H%M%S').tar.gz"

# S3 bucket name
S3_BUCKET="s3://jenkins-backup-kpr"

echo "Starting Jenkins backup process..."
echo "Backup file: $BACKUP_NAME"

# Create backup archive with sudo permissions
echo "Creating backup archive..."
sudo tar -czf /tmp/$BACKUP_NAME -C $JENKINS_HOME . 2>/dev/null || {
    echo "Full backup failed, trying essential directories only..."
    sudo tar -czf /tmp/$BACKUP_NAME \
        -C $JENKINS_HOME \
        --exclude='workspace' \
        --exclude='logs' \
        --exclude='war' \
        jobs/ users/ config.xml *.xml plugins/ secrets/ 2>/dev/null
}

# Change ownership of backup file to ubuntu user
sudo chown ubuntu:ubuntu /tmp/$BACKUP_NAME

# Check if backup file was created
if [ ! -f "/tmp/$BACKUP_NAME" ]; then
    echo "Error: Backup file was not created"
    exit 1
fi

echo "Backup archive created successfully"

# Upload backup to s3
echo "Uploading backup to S3..."
aws s3 cp /tmp/$BACKUP_NAME $S3_BUCKET

if [ $? -eq 0 ]; then
    echo "Backup uploaded successfully to $S3_BUCKET"
else
    echo "Error: Failed to upload backup to S3"
    exit 1
fi

echo "Backup process completed successfully!"
echo "Backup $BACKUP_NAME created and uploaded to $S3_BUCKET"

EOF