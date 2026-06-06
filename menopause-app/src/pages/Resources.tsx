import { useState } from 'react';
import { BookOpen, Clock, ChevronRight, X } from 'lucide-react';
import { Card, CardContent } from '../components/Card';
import { RESOURCES } from '../data/resources';

const CATEGORIES = ['All', ...new Set(RESOURCES.map((r) => r.category))];

export default function Resources() {
  const [filter, setFilter] = useState('All');
  const [selectedArticle, setSelectedArticle] = useState<string | null>(null);

  const filtered = filter === 'All' ? RESOURCES : RESOURCES.filter((r) => r.category === filter);
  const article = RESOURCES.find((r) => r.id === selectedArticle);

  if (article) {
    return (
      <div className="space-y-6 max-w-3xl">
        <button
          onClick={() => setSelectedArticle(null)}
          className="text-sm text-primary-600 hover:text-primary-700 font-medium"
        >
          ← Back to articles
        </button>

        <article>
          <div className="flex items-center gap-2 mb-2">
            <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-primary-100 text-primary-700">
              {article.category}
            </span>
            <span className="text-xs text-gray-400 flex items-center gap-1">
              <Clock className="w-3 h-3" /> {article.readTime}
            </span>
          </div>
          <h1 className="text-2xl md:text-3xl font-bold text-gray-900">{article.title}</h1>
          <p className="text-gray-500 mt-2">{article.summary}</p>

          <Card className="mt-6">
            <CardContent className="pt-6">
              <div className="prose prose-sm max-w-none text-gray-700 whitespace-pre-line leading-relaxed">
                {article.content.split('\n').map((paragraph, i) => {
                  if (paragraph.startsWith('**') && paragraph.endsWith('**')) {
                    return (
                      <h3 key={i} className="font-semibold text-gray-900 mt-4 mb-2">
                        {paragraph.replace(/\*\*/g, '')}
                      </h3>
                    );
                  }
                  if (paragraph.startsWith('- ')) {
                    return (
                      <li key={i} className="ml-4 text-gray-600">{paragraph.slice(2)}</li>
                    );
                  }
                  if (paragraph.trim()) {
                    return <p key={i} className="mb-3">{paragraph}</p>;
                  }
                  return null;
                })}
              </div>
            </CardContent>
          </Card>

          <div className="bg-accent-50 rounded-xl p-4 mt-6">
            <p className="text-sm text-gray-700">
              <strong>Disclaimer:</strong> This information is for educational purposes only and is not a substitute
              for professional medical advice. Always consult your healthcare provider.
            </p>
          </div>
        </article>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl md:text-3xl font-bold text-gray-900">Learn & Resources</h1>
        <p className="text-gray-500 mt-1">Evidence-based information to guide your menopause journey</p>
      </div>

      {/* Category filters */}
      <div className="flex flex-wrap gap-2">
        {CATEGORIES.map((cat) => (
          <button
            key={cat}
            onClick={() => setFilter(cat)}
            className={`px-4 py-2 rounded-full text-sm font-medium transition-colors ${
              filter === cat
                ? 'bg-primary-600 text-white'
                : 'bg-white text-gray-600 border border-gray-200 hover:border-primary-300'
            }`}
          >
            {cat}
          </button>
        ))}
      </div>

      {/* Featured banner */}
      <Card className="bg-gradient-to-r from-primary-500 to-primary-700 text-white border-0">
        <CardContent className="pt-6">
          <div className="flex items-start gap-4">
            <BookOpen className="w-10 h-10 shrink-0 opacity-80" />
            <div>
              <h2 className="text-lg font-bold">Knowledge is Power</h2>
              <p className="text-primary-100 text-sm mt-1">
                Understanding menopause helps you advocate for yourself and make informed decisions with your healthcare team.
              </p>
            </div>
          </div>
        </CardContent>
      </Card>

      {/* Article grid */}
      <div className="grid md:grid-cols-2 gap-4">
        {filtered.map((resource) => (
          <Card
            key={resource.id}
            onClick={() => setSelectedArticle(resource.id)}
            className="hover:shadow-md transition-all hover:-translate-y-0.5"
          >
            <CardContent className="pt-5">
              <div className="flex items-center gap-2 mb-3">
                <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-primary-100 text-primary-700">
                  {resource.category}
                </span>
                <span className="text-xs text-gray-400 flex items-center gap-1">
                  <Clock className="w-3 h-3" /> {resource.readTime}
                </span>
              </div>
              <h3 className="font-semibold text-gray-900 mb-2">{resource.title}</h3>
              <p className="text-sm text-gray-500 line-clamp-2">{resource.summary}</p>
              <span className="inline-flex items-center gap-1 text-sm font-medium text-primary-600 mt-3">
                Read article <ChevronRight className="w-4 h-4" />
              </span>
            </CardContent>
          </Card>
        ))}
      </div>

      {/* Emergency info */}
      <Card className="border-warm-200 bg-warm-50">
        <CardContent className="pt-5">
          <div className="flex items-start gap-3">
            <X className="w-5 h-5 text-warm-600 shrink-0 mt-0.5" />
            <div>
              <h3 className="font-semibold text-gray-900">Crisis Support</h3>
              <p className="text-sm text-gray-600 mt-1">
                If you're experiencing a mental health crisis, please reach out immediately:
              </p>
              <ul className="text-sm text-gray-700 mt-2 space-y-1">
                <li><strong>988 Suicide & Crisis Lifeline:</strong> Call or text 988</li>
                <li><strong>Crisis Text Line:</strong> Text HOME to 741741</li>
                <li><strong>Emergency:</strong> Call 911</li>
              </ul>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
