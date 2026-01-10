#!/usr/bin/env node
// Quick test script to verify setup

import { existsSync } from 'fs';
import { readFileSync } from 'fs';

console.log('🧪 Testing Backend Setup...\n');

let allGood = true;

// Check dependencies
console.log('📦 Checking dependencies...');
try {
  const packageJson = JSON.parse(readFileSync('package.json', 'utf8'));
  const required = ['express-rate-limit', 'winston', 'joi', 'compression', 'helmet'];
  
  for (const dep of required) {
    // Check if package exists in node_modules (works for both CommonJS and ES modules)
    const nodeModulesPath = `node_modules/${dep}`;
    const packageJsonPath = `node_modules/${dep}/package.json`;
    
    if (existsSync(nodeModulesPath) && existsSync(packageJsonPath)) {
      try {
        const depPackageJson = JSON.parse(readFileSync(packageJsonPath, 'utf8'));
        console.log(`  ✅ ${dep} (v${depPackageJson.version})`);
      } catch {
        console.log(`  ✅ ${dep}`);
      }
    } else {
      console.log(`  ❌ ${dep} - NOT INSTALLED`);
      console.log(`     Fix: npm install ${dep}`);
      allGood = false;
    }
  }
  
  if (!allGood) {
    console.log('\n  💡 Quick fix: npm install');
    console.log('     Or install individually: npm install express-rate-limit winston');
  }
} catch (error) {
  console.log('  ❌ Could not read package.json');
  console.log(`     Error: ${error.message}`);
  allGood = false;
}

// Check logs directory
console.log('\n📁 Checking directories...');
if (existsSync('logs')) {
  console.log('  ✅ logs/ directory exists');
} else {
  console.log('  ❌ logs/ directory missing - Run: mkdir -p logs');
  allGood = false;
}

// Check .env file
console.log('\n🔐 Checking configuration...');
if (existsSync('.env')) {
  console.log('  ✅ .env file exists');
  try {
    const envContent = readFileSync('.env', 'utf8');
    if (envContent.includes('OPENAI_API_KEY')) {
      console.log('  ✅ OPENAI_API_KEY found in .env');
    } else {
      console.log('  ⚠️  OPENAI_API_KEY not found in .env');
    }
  } catch {
    console.log('  ⚠️  Could not read .env');
  }
} else {
  console.log('  ⚠️  .env file not found (optional for development)');
}

// Check server.js
console.log('\n📄 Checking server.js...');
if (existsSync('server.js')) {
  console.log('  ✅ server.js exists');
  try {
    const serverContent = readFileSync('server.js', 'utf8');
    if (serverContent.includes('express-rate-limit')) {
      console.log('  ✅ Rate limiting imported');
    } else {
      console.log('  ❌ Rate limiting not found in server.js');
      allGood = false;
    }
    if (serverContent.includes('winston')) {
      console.log('  ✅ Winston logging imported');
    } else {
      console.log('  ❌ Winston not found in server.js');
      allGood = false;
    }
  } catch {
    console.log('  ⚠️  Could not read server.js');
  }
} else {
  console.log('  ❌ server.js not found');
  allGood = false;
}

console.log('\n' + '='.repeat(50));
if (allGood) {
  console.log('✅ All checks passed! Ready to start server.');
  console.log('\nNext: npm start');
} else {
  console.log('❌ Some checks failed. Please fix the issues above.');
  console.log('\nQuick fix: ./setup.sh');
}
console.log('='.repeat(50));
