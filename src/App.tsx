import { useState, useEffect } from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { HomePage } from './components/HomePage';
import { AdminLogin } from './components/AdminLogin';
import { AdminSignup } from './components/AdminSignup';
import { AdminDashboard } from './components/AdminDashboard';

function AppContent() {
  const [view, setView] = useState<'home' | 'admin' | 'signup'>('home');
  const { user, isAdmin, loading } = useAuth();

  useEffect(() => {
    if (window.location.pathname === '/admin') {
      setView('admin');
    } else if (window.location.pathname === '/admin/signup') {
      setView('signup');
    }
  }, []);

  useEffect(() => {
    const handlePopState = () => {
      if (window.location.pathname === '/admin') {
        setView('admin');
      } else if (window.location.pathname === '/admin/signup') {
        setView('signup');
      } else {
        setView('home');
      }
    };

    window.addEventListener('popstate', handlePopState);
    return () => window.removeEventListener('popstate', handlePopState);
  }, []);

  const navigateTo = (path: 'home' | 'admin') => {
    setView(path);
    window.history.pushState({}, '', path === 'home' ? '/' : '/admin');
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-100 flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  if (view === 'signup') {
    return <AdminSignup />;
  }

  if (view === 'admin') {
    if (!user) {
      return <AdminLogin />;
    }
    if (isAdmin) {
      return <AdminDashboard />;
    }
    return (
      <div className="min-h-screen bg-gray-100 flex items-center justify-center">
        <div className="bg-white rounded-xl shadow-lg p-8 max-w-md text-center">
          <p className="text-gray-900 mb-4">You do not have admin access.</p>
          <button
            onClick={() => navigateTo('home')}
            className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition"
          >
            Go to Home
          </button>
        </div>
      </div>
    );
  }

  return <HomePage />;
}

function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}

export default App;
