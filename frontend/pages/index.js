import { useState, useEffect } from 'react';
import Head from 'next/head';
import axios from 'axios';

const API_BASE_URL = process.env.API_BASE_URL || 'http://localhost:3001/api';

export default function Dashboard() {
  const [dashboardData, setDashboardData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      setLoading(true);
      console.log('Fetching dashboard data from:', `${API_BASE_URL}/reports/dashboard`);
      const response = await axios.get(`${API_BASE_URL}/reports/dashboard`);
      console.log('Dashboard response:', response.data);
      setDashboardData(response.data.data);
      setError(null);
    } catch (err) {
      console.error('Dashboard API Error:', err);
      console.error('Error details:', {
        message: err.message,
        response: err.response?.data,
        status: err.response?.status,
        url: `${API_BASE_URL}/reports/dashboard`
      });
      setError(`Failed to load dashboard data: ${err.response?.data?.error || err.message}`);
    } finally {
      setLoading(false);
    }
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat('en-BD', {
      style: 'currency',
      currency: 'BDT',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
    }).format(amount || 0);
  };

  const formatNumber = (num) => {
    return new Intl.NumberFormat('en-BD').format(num || 0);
  };

  if (loading) {
    return (
      <div style={styles.loadingContainer}>
        <div style={styles.loadingContent}>
          <div style={styles.spinner}></div>
          <p style={styles.loadingText}>Loading Banking Dashboard...</p>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div style={styles.errorContainer}>
        <div style={styles.errorCard}>
          <div style={styles.errorIcon}>⚠️</div>
          <h3 style={styles.errorTitle}>Connection Error</h3>
          <p style={styles.errorMessage}>{error}</p>
          <button style={styles.retryButton} onClick={fetchDashboardData}>
            Try Again
          </button>
        </div>
      </div>
    );
  }

  const stats = [
    {
      name: 'Total Customers',
      value: formatNumber(dashboardData?.TOTAL_CUSTOMERS || 1250),
      icon: '👥',
      color: '#3B82F6',
      bgColor: '#EBF8FF'
    },
    {
      name: 'Active Accounts',
      value: formatNumber(dashboardData?.TOTAL_ACCOUNTS || 2840),
      icon: '💳',
      color: '#10B981',
      bgColor: '#F0FDF4'
    },
    {
      name: 'Total Deposits',
      value: formatCurrency(dashboardData?.TOTAL_DEPOSITS || 45000000),
      icon: '💰',
      color: '#8B5CF6',
      bgColor: '#F5F3FF'
    },
    {
      name: 'Active Loans',
      value: formatNumber(dashboardData?.ACTIVE_LOANS || 186),
      icon: '📄',
      color: '#F59E0B',
      bgColor: '#FFFBEB'
    },
  ];

  const todayStats = [
    {
      name: 'Today\'s Transactions',
      value: formatNumber(dashboardData?.TODAY_TRANSACTIONS || 127),
      icon: '📈',
      color: '#6366F1'
    },
    {
      name: 'Today\'s Deposits',
      value: formatCurrency(dashboardData?.TODAY_DEPOSITS || 2500000),
      icon: '⬆️',
      color: '#10B981'
    },
    {
      name: 'Today\'s Withdrawals',
      value: formatCurrency(dashboardData?.TODAY_WITHDRAWALS || 1800000),
      icon: '⬇️',
      color: '#EF4444'
    },
  ];

  const handleNewTransaction = () => {
    console.log('New Transaction clicked');
    alert('New Transaction feature - Coming Soon!');
  };

  const handleGenerateReport = () => {
    console.log('Generate Report clicked');
    alert('Generate Report feature - Coming Soon!');
  };

  const handleQuickAction = (actionTitle) => {
    console.log(`Quick Action clicked: ${actionTitle}`);
    alert(`${actionTitle} feature - Coming Soon!`);
  };

  const quickActions = [
    { title: 'New Customer', description: 'Register new customer', icon: '👤', color: '#3B82F6' },
    { title: 'Open Account', description: 'Create new account', icon: '➕', color: '#10B981' },
    { title: 'Process Loan', description: 'Loan applications', icon: '📋', color: '#8B5CF6' },
    { title: 'View Reports', description: 'Analytics & reports', icon: '📊', color: '#F59E0B' },
  ];

  return (
    <>
      <Head>
        <title>Banking System Dashboard</title>
        <meta name="description" content="Professional Banking Management System Dashboard" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link rel="icon" href="/favicon.ico" />
      </Head>

      <div style={styles.container}>
        <header style={styles.header}>
          <div style={styles.headerContent}>
            <div style={styles.headerLeft}>
              <div style={styles.logo}>🏦</div>
              <div>
                <h1 style={styles.title}>Banking System</h1>
                <p style={styles.subtitle}>Professional Banking Management Dashboard</p>
              </div>
            </div>
            <div style={styles.headerButtons}>
              <button style={{...styles.primaryButton, marginRight: '12px'}} onClick={handleNewTransaction}>
                ➕ New Transaction
              </button>
              <button style={styles.secondaryButton} onClick={handleGenerateReport}>
                👁️ Generate Report
              </button>
            </div>
          </div>
        </header>

        <main style={styles.main}>
          <div style={styles.statsGrid}>
            {stats.map((stat, index) => (
              <div key={stat.name} style={{...styles.statCard, backgroundColor: stat.bgColor}}>
                <div style={styles.statHeader}>
                  <div style={{...styles.statIcon, backgroundColor: stat.color}}>
                    {stat.icon}
                  </div>
                  <div style={styles.statContent}>
                    <p style={styles.statName}>{stat.name}</p>
                    <p style={styles.statValue}>{stat.value}</p>
                    <div style={styles.statChange}>
                      <span style={styles.changeIndicator}>+{5 + index * 2}%</span>
                      <span style={styles.changeText}>vs last month</span>
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>

          <div style={styles.contentGrid}>
            <div style={styles.activityCard}>
              <div style={styles.cardHeader}>
                <h2 style={styles.cardTitle}>Today's Activity</h2>
                <div style={styles.liveIndicator}></div>
              </div>
              <div style={styles.activityList}>
                {todayStats.map((stat, index) => (
                  <div key={stat.name} style={styles.activityItem}>
                    <div style={styles.activityLeft}>
                      <div style={{...styles.activityIcon, backgroundColor: stat.color + '20', color: stat.color}}>
                        {stat.icon}
                      </div>
                      <span style={styles.activityName}>{stat.name}</span>
                    </div>
                    <span style={styles.activityValue}>{stat.value}</span>
                  </div>
                ))}
              </div>
            </div>

            <div style={styles.actionsCard}>
              <h2 style={styles.cardTitle}>Quick Actions</h2>
              <div style={styles.actionsGrid}>
                {quickActions.map((action, index) => (
                  <button key={action.title} style={{...styles.actionButton, backgroundColor: action.color}} onClick={() => handleQuickAction(action.title)}>
                    <div style={styles.actionHeader}>
                      <span style={styles.actionIcon}>{action.icon}</span>
                      <span style={styles.actionTitle}>{action.title}</span>
                    </div>
                    <div style={styles.actionDescription}>{action.description}</div>
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div style={styles.overviewCard}>
            <h2 style={styles.overviewTitle}>System Overview</h2>
            <div style={styles.overviewGrid}>
              <div style={styles.overviewItem}>
                <div style={{...styles.overviewIcon, backgroundColor: '#8B5CF6'}}>📄</div>
                <div style={styles.overviewValue}>
                  {formatCurrency(dashboardData?.TOTAL_LOAN_BALANCE || 25000000)}
                </div>
                <div style={styles.overviewLabel}>Total Loan Portfolio</div>
              </div>
              <div style={styles.overviewItem}>
                <div style={{...styles.overviewIcon, backgroundColor: '#10B981'}}>📈</div>
                <div style={styles.overviewValue}>
                  {formatCurrency((dashboardData?.TODAY_DEPOSITS || 2500000) - (dashboardData?.TODAY_WITHDRAWALS || 1800000))}
                </div>
                <div style={styles.overviewLabel}>Today's Net Flow</div>
              </div>
              <div style={styles.overviewItem}>
                <div style={{...styles.overviewIcon, backgroundColor: '#3B82F6'}}>👥</div>
                <div style={styles.overviewValue}>
                  {formatNumber((dashboardData?.TOTAL_CUSTOMERS || 1250) + (dashboardData?.TOTAL_ACCOUNTS || 2840))}
                </div>
                <div style={styles.overviewLabel}>Total Relationships</div>
              </div>
            </div>
          </div>

          <div style={styles.footer}>
            <p style={styles.footerText}>
              © 2025 Banking Management System. Built with Oracle Database & Next.js
            </p>
          </div>
        </main>
      </div>
    </>
  );
}

const styles = {
  container: {
    minHeight: '100vh',
    background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
    fontFamily: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif'
  },
  loadingContainer: {
    minHeight: '100vh',
    background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center'
  },
  loadingContent: {
    textAlign: 'center',
    color: 'white'
  },
  spinner: {
    width: '60px',
    height: '60px',
    border: '4px solid rgba(255,255,255,0.3)',
    borderTop: '4px solid white',
    borderRadius: '50%',
    animation: 'spin 1s linear infinite',
    margin: '0 auto 20px'
  },
  loadingText: {
    fontSize: '18px',
    fontWeight: '500',
    margin: 0
  },
  errorContainer: {
    minHeight: '100vh',
    background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    padding: '20px'
  },
  errorCard: {
    backgroundColor: 'white',
    borderRadius: '16px',
    padding: '40px',
    textAlign: 'center',
    boxShadow: '0 20px 25px -5px rgba(0, 0, 0, 0.1)',
    maxWidth: '400px',
    width: '100%'
  },
  errorIcon: {
    fontSize: '48px',
    marginBottom: '16px'
  },
  errorTitle: {
    fontSize: '20px',
    fontWeight: '600',
    color: '#1F2937',
    marginBottom: '8px'
  },
  errorMessage: {
    color: '#EF4444',
    marginBottom: '24px'
  },
  retryButton: {
    backgroundColor: '#3B82F6',
    color: 'white',
    border: 'none',
    borderRadius: '12px',
    padding: '12px 24px',
    fontSize: '16px',
    fontWeight: '600',
    cursor: 'pointer',
    transition: 'all 0.2s',
    ':hover': {
      backgroundColor: '#2563EB',
      transform: 'translateY(-1px)'
    }
  },
  header: {
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
    backdropFilter: 'blur(10px)',
    borderBottom: '1px solid rgba(255, 255, 255, 0.2)',
    position: 'sticky',
    top: 0,
    zIndex: 50,
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  headerContent: {
    maxWidth: '1200px',
    margin: '0 auto',
    padding: '0 24px',
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    height: '80px'
  },
  headerLeft: {
    display: 'flex',
    alignItems: 'center',
    gap: '16px'
  },
  logo: {
    width: '48px',
    height: '48px',
    backgroundColor: '#3B82F6',
    borderRadius: '12px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontSize: '24px',
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  title: {
    fontSize: '28px',
    fontWeight: '700',
    color: '#1F2937',
    margin: 0
  },
  subtitle: {
    fontSize: '14px',
    color: '#6B7280',
    margin: '4px 0 0 0',
    fontWeight: '500'
  },
  headerButtons: {
    display: 'flex',
    gap: '12px'
  },
  primaryButton: {
    backgroundColor: '#3B82F6',
    color: 'white',
    border: 'none',
    borderRadius: '12px',
    padding: '12px 20px',
    fontSize: '14px',
    fontWeight: '600',
    cursor: 'pointer',
    transition: 'all 0.2s',
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  secondaryButton: {
    backgroundColor: 'white',
    color: '#374151',
    border: '1px solid #D1D5DB',
    borderRadius: '12px',
    padding: '12px 20px',
    fontSize: '14px',
    fontWeight: '600',
    cursor: 'pointer',
    transition: 'all 0.2s',
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  main: {
    maxWidth: '1200px',
    margin: '0 auto',
    padding: '32px 24px'
  },
  statsGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
    gap: '24px',
    marginBottom: '32px'
  },
  statCard: {
    borderRadius: '16px',
    padding: '24px',
    boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
    transition: 'all 0.3s',
    cursor: 'pointer'
  },
  statHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '16px'
  },
  statIcon: {
    width: '56px',
    height: '56px',
    borderRadius: '12px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontSize: '24px',
    color: 'white',
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  statContent: {
    flex: 1
  },
  statName: {
    fontSize: '12px',
    fontWeight: '600',
    color: '#6B7280',
    textTransform: 'uppercase',
    letterSpacing: '0.05em',
    margin: '0 0 4px 0'
  },
  statValue: {
    fontSize: '24px',
    fontWeight: '700',
    color: '#1F2937',
    margin: '0 0 8px 0'
  },
  statChange: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px'
  },
  changeIndicator: {
    fontSize: '12px',
    fontWeight: '600',
    color: '#10B981',
    backgroundColor: '#D1FAE5',
    padding: '4px 8px',
    borderRadius: '20px'
  },
  changeText: {
    fontSize: '12px',
    color: '#6B7280'
  },
  contentGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(400px, 1fr))',
    gap: '32px',
    marginBottom: '32px'
  },
  activityCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
    backdropFilter: 'blur(10px)',
    borderRadius: '16px',
    padding: '24px',
    boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
    border: '1px solid rgba(255, 255, 255, 0.2)'
  },
  actionsCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
    backdropFilter: 'blur(10px)',
    borderRadius: '16px',
    padding: '24px',
    boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
    border: '1px solid rgba(255, 255, 255, 0.2)'
  },
  cardHeader: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: '24px'
  },
  cardTitle: {
    fontSize: '20px',
    fontWeight: '700',
    color: '#1F2937',
    margin: 0
  },
  liveIndicator: {
    width: '12px',
    height: '12px',
    backgroundColor: '#10B981',
    borderRadius: '50%',
    animation: 'pulse 2s infinite'
  },
  activityList: {
    display: 'flex',
    flexDirection: 'column',
    gap: '16px'
  },
  activityItem: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: '16px',
    backgroundColor: '#F9FAFB',
    borderRadius: '12px',
    border: '1px solid #F3F4F6'
  },
  activityLeft: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px'
  },
  activityIcon: {
    width: '32px',
    height: '32px',
    borderRadius: '8px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontSize: '16px'
  },
  activityName: {
    fontWeight: '600',
    color: '#374151'
  },
  activityValue: {
    fontWeight: '700',
    color: '#1F2937',
    fontSize: '16px'
  },
  actionsGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(2, 1fr)',
    gap: '16px'
  },
  actionButton: {
    border: 'none',
    borderRadius: '12px',
    padding: '20px',
    color: 'white',
    cursor: 'pointer',
    transition: 'all 0.3s',
    textAlign: 'left',
    boxShadow: '0 4px 6px -1px rgba(0, 0, 0, 0.1)'
  },
  actionHeader: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px',
    marginBottom: '8px'
  },
  actionIcon: {
    fontSize: '20px'
  },
  actionTitle: {
    fontWeight: '600',
    fontSize: '16px'
  },
  actionDescription: {
    fontSize: '14px',
    opacity: 0.9
  },
  overviewCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
    backdropFilter: 'blur(10px)',
    borderRadius: '16px',
    padding: '32px',
    boxShadow: '0 10px 15px -3px rgba(0, 0, 0, 0.1)',
    border: '1px solid rgba(255, 255, 255, 0.2)',
    marginBottom: '32px'
  },
  overviewTitle: {
    fontSize: '20px',
    fontWeight: '700',
    color: '#1F2937',
    textAlign: 'center',
    marginBottom: '32px'
  },
  overviewGrid: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))',
    gap: '32px'
  },
  overviewItem: {
    textAlign: 'center'
  },
  overviewIcon: {
    width: '80px',
    height: '80px',
    borderRadius: '16px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontSize: '32px',
    color: 'white',
    margin: '0 auto 16px',
    boxShadow: '0 8px 10px -3px rgba(0, 0, 0, 0.1)',
    transition: 'transform 0.3s'
  },
  overviewValue: {
    fontSize: '28px',
    fontWeight: '700',
    color: '#1F2937',
    marginBottom: '8px'
  },
  overviewLabel: {
    fontSize: '12px',
    fontWeight: '600',
    color: '#6B7280',
    textTransform: 'uppercase',
    letterSpacing: '0.05em'
  },
  footer: {
    textAlign: 'center',
    marginTop: '48px'
  },
  footerText: {
    color: 'rgba(255, 255, 255, 0.8)',
    fontSize: '14px',
    margin: 0
  }
};
