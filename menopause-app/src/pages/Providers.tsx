import { useState } from 'react';
import { format } from 'date-fns';
import {
  Star,
  MapPin,
  Video,
  Calendar,
  CheckCircle,
  Search,
  Filter,
} from 'lucide-react';
import { Card, CardContent } from '../components/Card';
import { Button } from '../components/Button';
import { HEALTHCARE_PROVIDERS } from '../data/providers';
import { useLocalStorage } from '../hooks/useLocalStorage';
import type { AppointmentRequest } from '../types';

export default function Providers() {
  const [search, setSearch] = useState('');
  const [telehealthOnly, setTelehealthOnly] = useState(false);
  const [selectedProvider, setSelectedProvider] = useState<string | null>(null);
  const [appointments, setAppointments] = useLocalStorage<AppointmentRequest[]>('lunawell-appointments', []);
  const [bookingForm, setBookingForm] = useState({
    date: format(new Date(), 'yyyy-MM-dd'),
    type: 'telehealth' as 'telehealth' | 'in-person',
    reason: '',
  });
  const [booked, setBooked] = useState(false);

  const filtered = HEALTHCARE_PROVIDERS.filter((p) => {
    const matchesSearch =
      !search ||
      p.name.toLowerCase().includes(search.toLowerCase()) ||
      p.specialty.toLowerCase().includes(search.toLowerCase()) ||
      p.location.toLowerCase().includes(search.toLowerCase());
    const matchesTelehealth = !telehealthOnly || p.acceptsTelehealth;
    return matchesSearch && matchesTelehealth;
  });

  const provider = HEALTHCARE_PROVIDERS.find((p) => p.id === selectedProvider);

  const handleBook = (e: React.FormEvent) => {
    e.preventDefault();
    if (!provider) return;

    const appointment: AppointmentRequest = {
      id: crypto.randomUUID(),
      providerId: provider.id,
      providerName: provider.name,
      date: bookingForm.date,
      type: bookingForm.type,
      reason: bookingForm.reason,
      status: 'pending',
      createdAt: format(new Date(), 'yyyy-MM-dd'),
    };

    setAppointments([...appointments, appointment]);
    setBooked(true);
  };

  if (booked && provider) {
    return (
      <div className="space-y-6 max-w-lg mx-auto text-center">
        <CheckCircle className="w-16 h-16 text-green-500 mx-auto" />
        <h1 className="text-2xl font-bold text-gray-900">Appointment Requested!</h1>
        <p className="text-gray-500">
          Your request with {provider.name} has been submitted. You'll receive a confirmation shortly.
        </p>
        <Card>
          <CardContent className="pt-5 text-left space-y-2">
            <p className="text-sm"><strong>Provider:</strong> {provider.name}</p>
            <p className="text-sm"><strong>Date:</strong> {bookingForm.date}</p>
            <p className="text-sm"><strong>Type:</strong> {bookingForm.type === 'telehealth' ? 'Video Visit' : 'In-Person'}</p>
            <p className="text-sm"><strong>Status:</strong> <span className="text-warm-600">Pending confirmation</span></p>
          </CardContent>
        </Card>
        <Button onClick={() => { setBooked(false); setSelectedProvider(null); }}>
          Back to Providers
        </Button>
      </div>
    );
  }

  if (provider) {
    return (
      <div className="space-y-6 max-w-2xl mx-auto">
        <button
          onClick={() => setSelectedProvider(null)}
          className="text-sm text-primary-600 hover:text-primary-700 font-medium"
        >
          ← Back to providers
        </button>

        <Card>
          <CardContent className="pt-6">
            <div className="flex items-start gap-4">
              <div
                className="w-16 h-16 rounded-2xl flex items-center justify-center text-white text-xl font-bold shrink-0"
                style={{ backgroundColor: provider.imageColor }}
              >
                {provider.name.split(' ').map((n) => n[0]).join('').slice(0, 2)}
              </div>
              <div>
                <h2 className="text-xl font-bold text-gray-900">{provider.name}</h2>
                <p className="text-sm text-gray-500">{provider.title}</p>
                <p className="text-sm font-medium text-primary-600 mt-1">{provider.specialty}</p>
                <div className="flex items-center gap-3 mt-2 text-sm text-gray-500">
                  <span className="flex items-center gap-1">
                    <Star className="w-4 h-4 text-warm-500 fill-warm-500" />
                    {provider.rating} ({provider.reviewCount} reviews)
                  </span>
                  <span className="flex items-center gap-1">
                    <MapPin className="w-4 h-4" /> {provider.location}
                  </span>
                </div>
              </div>
            </div>

            <p className="text-sm text-gray-600 mt-4 leading-relaxed">{provider.bio}</p>

            <div className="flex flex-wrap gap-2 mt-4">
              {provider.acceptsTelehealth && (
                <span className="inline-flex items-center gap-1 text-xs font-medium px-3 py-1.5 rounded-full bg-accent-100 text-accent-700">
                  <Video className="w-3 h-3" /> Telehealth Available
                </span>
              )}
              <span className="inline-flex items-center gap-1 text-xs font-medium px-3 py-1.5 rounded-full bg-green-100 text-green-700">
                <Calendar className="w-3 h-3" /> Next: {provider.nextAvailable}
              </span>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className="pt-6">
            <h3 className="font-semibold text-gray-900 mb-4">Request an Appointment</h3>
            <form onSubmit={handleBook} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Preferred Date</label>
                <input
                  type="date"
                  value={bookingForm.date}
                  onChange={(e) => setBookingForm({ ...bookingForm, date: e.target.value })}
                  min={format(new Date(), 'yyyy-MM-dd')}
                  className="w-full px-4 py-2.5 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary-300 outline-none"
                  required
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">Visit Type</label>
                <div className="flex gap-3">
                  {provider.acceptsTelehealth && (
                    <button
                      type="button"
                      onClick={() => setBookingForm({ ...bookingForm, type: 'telehealth' })}
                      className={`flex-1 p-3 rounded-xl border-2 text-sm font-medium transition-all ${
                        bookingForm.type === 'telehealth'
                          ? 'border-primary-500 bg-primary-50 text-primary-700'
                          : 'border-gray-100 text-gray-600'
                      }`}
                    >
                      <Video className="w-5 h-5 mx-auto mb-1" />
                      Video Visit
                    </button>
                  )}
                  <button
                    type="button"
                    onClick={() => setBookingForm({ ...bookingForm, type: 'in-person' })}
                    className={`flex-1 p-3 rounded-xl border-2 text-sm font-medium transition-all ${
                      bookingForm.type === 'in-person'
                        ? 'border-primary-500 bg-primary-50 text-primary-700'
                        : 'border-gray-100 text-gray-600'
                    }`}
                  >
                    <MapPin className="w-5 h-5 mx-auto mb-1" />
                    In-Person
                  </button>
                </div>
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">Reason for Visit</label>
                <textarea
                  value={bookingForm.reason}
                  onChange={(e) => setBookingForm({ ...bookingForm, reason: e.target.value })}
                  placeholder="Describe your symptoms or what you'd like to discuss..."
                  rows={3}
                  className="w-full px-4 py-2.5 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary-300 outline-none resize-none"
                  required
                />
              </div>

              <Button type="submit" size="lg" className="w-full">
                Request Appointment
              </Button>
            </form>
          </CardContent>
        </Card>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl md:text-3xl font-bold text-gray-900">Find Healthcare Professionals</h1>
        <p className="text-gray-500 mt-1">Connect with menopause-informed specialists near you or via telehealth</p>
      </div>

      {/* Search & filters */}
      <div className="flex flex-col sm:flex-row gap-3">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search by name, specialty, or location..."
            className="w-full pl-10 pr-4 py-2.5 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary-300 outline-none bg-white"
          />
        </div>
        <button
          onClick={() => setTelehealthOnly(!telehealthOnly)}
          className={`flex items-center gap-2 px-4 py-2.5 rounded-xl border text-sm font-medium transition-colors ${
            telehealthOnly
              ? 'border-accent-500 bg-accent-50 text-accent-700'
              : 'border-gray-200 bg-white text-gray-600 hover:border-accent-300'
          }`}
        >
          <Filter className="w-4 h-4" />
          <Video className="w-4 h-4" />
          Telehealth Only
        </button>
      </div>

      {/* Upcoming appointments */}
      {appointments.length > 0 && (
        <Card className="border-green-200 bg-green-50/50">
          <CardContent className="pt-5">
            <h3 className="font-semibold text-gray-900 mb-3">Your Appointments</h3>
            <div className="space-y-2">
              {appointments.map((apt) => (
                <div key={apt.id} className="flex items-center justify-between text-sm bg-white rounded-lg p-3">
                  <div>
                    <p className="font-medium text-gray-800">{apt.providerName}</p>
                    <p className="text-xs text-gray-500">{apt.date} · {apt.type}</p>
                  </div>
                  <span className={`text-xs font-semibold px-2 py-1 rounded-full ${
                    apt.status === 'confirmed' ? 'bg-green-100 text-green-700' : 'bg-warm-100 text-warm-700'
                  }`}>
                    {apt.status}
                  </span>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      )}

      {/* Provider list */}
      <div className="grid md:grid-cols-2 gap-4">
        {filtered.map((p) => (
          <Card
            key={p.id}
            onClick={() => setSelectedProvider(p.id)}
            className="hover:shadow-md transition-all hover:-translate-y-0.5"
          >
            <CardContent className="pt-5">
              <div className="flex items-start gap-4">
                <div
                  className="w-14 h-14 rounded-xl flex items-center justify-center text-white font-bold shrink-0"
                  style={{ backgroundColor: p.imageColor }}
                >
                  {p.name.split(' ').map((n) => n[0]).join('').slice(0, 2)}
                </div>
                <div className="flex-1 min-w-0">
                  <h3 className="font-semibold text-gray-900">{p.name}</h3>
                  <p className="text-xs text-gray-500">{p.title}</p>
                  <p className="text-sm text-primary-600 font-medium mt-0.5">{p.specialty}</p>
                  <div className="flex items-center gap-3 mt-2 text-xs text-gray-500">
                    <span className="flex items-center gap-1">
                      <Star className="w-3 h-3 text-warm-500 fill-warm-500" />
                      {p.rating}
                    </span>
                    <span className="flex items-center gap-1">
                      <MapPin className="w-3 h-3" /> {p.location}
                    </span>
                  </div>
                  <div className="flex flex-wrap gap-1.5 mt-2">
                    {p.acceptsTelehealth && (
                      <span className="text-xs px-2 py-0.5 rounded-full bg-accent-100 text-accent-700">Telehealth</span>
                    )}
                    <span className="text-xs px-2 py-0.5 rounded-full bg-green-100 text-green-700">
                      {p.nextAvailable}
                    </span>
                  </div>
                </div>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>

      {filtered.length === 0 && (
        <div className="text-center py-12 text-gray-400">
          <p>No providers match your search. Try adjusting your filters.</p>
        </div>
      )}
    </div>
  );
}
