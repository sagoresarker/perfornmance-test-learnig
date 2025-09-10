# Apache JMeter Setup for Load Testing

## Installation

### macOS (using Homebrew)
```bash
# Install JMeter
brew install jmeter

# Or download from official site
# https://jmeter.apache.org/download_jmeter.cgi
```

### Manual Installation
```bash
# Download JMeter (replace version with latest)
wget https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-5.6.2.tgz
tar -xzf apache-jmeter-5.6.2.tgz
cd apache-jmeter-5.6.2/bin
./jmeter.sh
```

## JMeter Test Plan Structure

### Basic Test Plan Components:
1. **Thread Group** - Define number of users and test duration
2. **HTTP Request Defaults** - Set base URL and common parameters
3. **HTTP Request Samplers** - Individual API endpoints
4. **Listeners** - Results visualization (Graph Results, View Results Tree)
5. **Timers** - Control request timing
6. **Assertions** - Validate responses

### Test Scenarios:
- **Load Test**: Normal expected load
- **Stress Test**: Beyond normal capacity
- **Spike Test**: Sudden traffic spikes
- **Volume Test**: Large amounts of data
- **Endurance Test**: Extended period testing

## JMeter Configuration Files

The test plans will be created in the `performance-tests/jmeter/` directory.
