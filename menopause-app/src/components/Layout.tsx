import { NavLink, Outlet } from 'react-router-dom';
import {
  LayoutDashboard,
  Activity,
  ClipboardCheck,
  BookOpen,
  Stethoscope,
  Menu,
  X,
  Moon,
} from 'lucide-react';
import { useState } from 'react';

const navItems = [
  { to: '/', label: 'Dashboard', icon: LayoutDashboard },
  { to: '/tracker', label: 'Symptom Tracker', icon: Activity },
  { to: '/health-check', label: 'Health Check', icon: ClipboardCheck },
  { to: '/resources', label: 'Learn', icon: BookOpen },
  { to: '/providers', label: 'Find Care', icon: Stethoscope },
];

export default function Layout() {
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <div className="min-h-screen flex">
      {/* Sidebar - desktop */}
      <aside className="hidden lg:flex lg:flex-col lg:w-64 bg-white border-r border-primary-100 shadow-sm">
        <div className="p-6 border-b border-primary-100">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-primary-500 to-primary-700 flex items-center justify-center">
              <Moon className="w-5 h-5 text-white" />
            </div>
            <div>
              <h1 className="font-bold text-lg text-primary-800">LunaWell</h1>
              <p className="text-xs text-gray-500">Menopause Companion</p>
            </div>
          </div>
        </div>
        <nav className="flex-1 p-4 space-y-1">
          {navItems.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              end={to === '/'}
              className={({ isActive }) =>
                `flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium transition-all ${
                  isActive
                    ? 'bg-primary-100 text-primary-700 shadow-sm'
                    : 'text-gray-600 hover:bg-primary-50 hover:text-primary-600'
                }`
              }
            >
              <Icon className="w-5 h-5" />
              {label}
            </NavLink>
          ))}
        </nav>
        <div className="p-4 border-t border-primary-100">
          <div className="bg-gradient-to-r from-primary-50 to-accent-50 rounded-xl p-4">
            <p className="text-xs font-medium text-primary-700">Need support?</p>
            <p className="text-xs text-gray-500 mt-1">Connect with a menopause specialist today.</p>
            <NavLink
              to="/providers"
              className="mt-2 inline-block text-xs font-semibold text-primary-600 hover:text-primary-700"
            >
              Find a provider →
            </NavLink>
          </div>
        </div>
      </aside>

      {/* Mobile header */}
      <div className="flex-1 flex flex-col min-w-0">
        <header className="lg:hidden bg-white border-b border-primary-100 px-4 py-3 flex items-center justify-between sticky top-0 z-40">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-lg bg-gradient-to-br from-primary-500 to-primary-700 flex items-center justify-center">
              <Moon className="w-4 h-4 text-white" />
            </div>
            <span className="font-bold text-primary-800">LunaWell</span>
          </div>
          <button
            onClick={() => setMobileOpen(!mobileOpen)}
            className="p-2 rounded-lg hover:bg-primary-50"
            aria-label="Toggle menu"
          >
            {mobileOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </header>

        {/* Mobile nav overlay */}
        {mobileOpen && (
          <div className="lg:hidden fixed inset-0 z-50 bg-black/30" onClick={() => setMobileOpen(false)}>
            <nav
              className="absolute right-0 top-0 h-full w-72 bg-white shadow-xl p-4"
              onClick={(e) => e.stopPropagation()}
            >
              {navItems.map(({ to, label, icon: Icon }) => (
                <NavLink
                  key={to}
                  to={to}
                  end={to === '/'}
                  onClick={() => setMobileOpen(false)}
                  className={({ isActive }) =>
                    `flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium mb-1 ${
                      isActive ? 'bg-primary-100 text-primary-700' : 'text-gray-600'
                    }`
                  }
                >
                  <Icon className="w-5 h-5" />
                  {label}
                </NavLink>
              ))}
            </nav>
          </div>
        )}

        <main className="flex-1 p-4 md:p-6 lg:p-8 max-w-6xl mx-auto w-full">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
