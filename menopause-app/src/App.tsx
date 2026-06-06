import { BrowserRouter, Routes, Route } from 'react-router-dom';
import Layout from './components/Layout';
import Dashboard from './pages/Dashboard';
import SymptomTracker from './pages/SymptomTracker';
import HealthCheck from './pages/HealthCheck';
import Resources from './pages/Resources';
import Providers from './pages/Providers';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<Layout />}>
          <Route index element={<Dashboard />} />
          <Route path="tracker" element={<SymptomTracker />} />
          <Route path="health-check" element={<HealthCheck />} />
          <Route path="resources" element={<Resources />} />
          <Route path="providers" element={<Providers />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
